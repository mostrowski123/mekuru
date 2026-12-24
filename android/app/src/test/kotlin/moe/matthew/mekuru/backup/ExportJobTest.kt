package moe.matthew.mekuru.backup

import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.RandomAccessFile
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/**
 * Every interruption the job can suffer must converge, on the next run, to
 * the same archive a one-shot export produces.
 */
class ExportJobTest {
    @get:Rule
    val tmp = TemporaryFolder()

    private lateinit var sources: File
    private lateinit var support: File
    private lateinit var store: JobStore
    private lateinit var target: File
    private lateinit var plan: List<PlanEntry>
    private lateinit var spec: JobSpec

    @Before
    fun setUp() {
        sources = tmp.newFolder("sources")
        support = tmp.newFolder("support")
        store = JobStore.forRoot(support)
        target = File(tmp.newFolder("out"), "mekuru-full-backup.zip")
        plan = JobTestSupport.seedSources(sources)
        JobTestSupport.writePlan(store, plan)
        spec = JobTestSupport.exportSpec(target, plan)
    }

    private fun commit(io: JobIo = FileJobIo()): JobSpec {
        val created = io.createPartial(spec)
        store.writeSpec(created)
        return created
    }

    private fun run(
        io: JobIo = FileJobIo(),
        control: JobControl = JobControl(),
        checkpointBytes: Long = 1L,
    ): Map<String, Any?> = ExportJob(store, store.readSpec()!!, io, control, checkpointBytes = checkpointBytes).run()

    private fun expected(): Map<String, ByteArray> = plan.associate {
        val file = if (it.path.startsWith("file:")) File(java.net.URI(it.path)) else File(it.path)
        it.name to file.readBytes()
    }

    private fun assertComplete(result: Map<String, Any?>) {
        assertEquals(JobStore.STATUS_DONE, result["status"])
        assertEquals(target.path, result["location"])
        assertEquals(plan.size, result["entries"])
        assertEquals(true, result["renamed"])
        val zip = JobTestSupport.readZip(target)
        assertEquals(plan.map { it.name }, zip.keys.toList())
        for ((name, bytes) in expected()) assertArrayEquals(name, bytes, zip[name])
        assertFalse(File(target.path + FileJobIo.PARTIAL_SUFFIX).exists())
        assertEquals(listOf("result.json"), store.dir.list()!!.toList())
    }

    private fun oneShotBytes(): ByteArray {
        val other = File(tmp.newFolder("oneshot"), "one.zip")
        val otherStore = JobStore(tmp.newFolder("store2"), tmp.newFolder("st2"))
        JobTestSupport.writePlan(otherStore, plan)
        val created = FileJobIo().createPartial(JobTestSupport.exportSpec(other, plan))
        otherStore.writeSpec(created)
        ExportJob(otherStore, created, FileJobIo(), JobControl(), checkpointBytes = Long.MAX_VALUE).run()
        return other.readBytes()
    }

    @Test
    fun writesACompleteArchiveAndItsResult() {
        commit()
        val result = run()
        assertComplete(result)
        assertEquals(target.length(), result["bytes"])
        assertEquals(0, result["skippedFiles"])
    }

    @Test
    fun anEntryNamedByUriIsOpenedThroughTheIoWithItsOwnTime() {
        // Pages of a linked manga arrive as document URIs with their own
        // modification time; the file: form is what the plain-file io accepts.
        val page = JobTestSupport.write(File(sources, "linked/001.jpg"), ByteArray(4096) { it.toByte() })
        val mtime = 1_600_000_000_000L
        plan = plan + PlanEntry(page.toURI().toString(), "Manga/漫画/pages/001.jpg", page.length(), 0, mtime)
        JobTestSupport.writePlan(store, plan)
        spec = JobTestSupport.exportSpec(target, plan)
        commit()

        val result = run()

        assertComplete(result)
        java.util.zip.ZipFile(target).use { zip ->
            val entry = zip.getEntry("Manga/漫画/pages/001.jpg")
            assertTrue(Math.abs(entry.time - mtime) < 2_000)
        }
    }

    @Test
    fun abortThenResumeMatchesAOneShotExportByteForByte() {
        commit()
        val control = JobControl().apply { abortAfterBytes = 400 * 1024 }
        try {
            run(control = control)
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
            // like a process death mid-entry
        }
        val partial = File(target.path + FileJobIo.PARTIAL_SUFFIX)
        assertTrue(partial.exists())
        assertTrue(store.specFile.exists())
        val state = ZipJournal(store.journalFile).parseExport()
        assertTrue("a checkpoint should exist", state.ckptOffset > 0)
        assertTrue(state.next in 1 until plan.size)

        val result = run()
        assertComplete(result)
        assertArrayEquals(oneShotBytes(), target.readBytes())
    }

    @Test
    fun aTornJournalBatchIsRedone() {
        commit()
        try {
            run(control = JobControl().apply { abortAfterBytes = 400 * 1024 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        store.journalFile.appendText("{\"e\":9,\"n\":\"torn\",\"mt\":1,\"crc\":1,\"cs\":1")
        val result = run()
        assertComplete(result)
        assertArrayEquals(oneShotBytes(), target.readBytes())
    }

    @Test
    fun aPartialShorterThanTheCheckpointStartsOver() {
        commit()
        try {
            run(control = JobControl().apply { abortAfterBytes = 400 * 1024 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        RandomAccessFile(File(target.path + FileJobIo.PARTIAL_SUFFIX), "rw").use { it.setLength(10) }
        val result = run()
        assertComplete(result)
        assertArrayEquals(oneShotBytes(), target.readBytes())
    }

    @Test
    fun aDeletedPartialIsRecreated() {
        commit()
        try {
            run(control = JobControl().apply { abortAfterBytes = 400 * 1024 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        assertTrue(File(target.path + FileJobIo.PARTIAL_SUFFIX).delete())
        val result = run()
        assertComplete(result)
    }

    @Test
    fun aTargetThatCannotSeekStartsOverAndStillFinishes() {
        val io = FileJobIo(seekable = false)
        commit(io)
        try {
            run(io = io, control = JobControl().apply { abortAfterBytes = 400 * 1024 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        val result = run(io = io)
        assertComplete(result)
        assertArrayEquals(oneShotBytes(), target.readBytes())
    }

    @Test
    fun aCrashAfterFinishingOnlyRenames() {
        commit()
        var renameCalls = 0
        val flakyRename = object : JobIo by FileJobIo() {
            override fun finalizePartial(spec: JobSpec): Finalized {
                if (renameCalls++ == 0) throw java.io.IOException("provider hiccup")
                return FileJobIo().finalizePartial(spec)
            }
        }
        try {
            run(io = flakyRename)
            fail("expected the rename failure")
        } catch (_: java.io.IOException) {
        }
        assertTrue(ZipJournal(store.journalFile).parseExport().finished)
        val partialBytes = File(target.path + FileJobIo.PARTIAL_SUFFIX).readBytes()

        val result = run(io = flakyRename)
        assertComplete(result)
        assertArrayEquals(partialBytes, target.readBytes())
        assertEquals(2, renameCalls)
    }

    @Test
    fun aCrashAfterTheRenameStillReportsSuccess() {
        commit()
        var calls = 0
        val crashAfterRename = object : JobIo by FileJobIo() {
            override fun finalizePartial(spec: JobSpec): Finalized {
                val finalized = FileJobIo().finalizePartial(spec)
                if (calls++ == 0) throw java.io.IOException("died after rename")
                return finalized
            }
        }
        try {
            run(io = crashAfterRename)
            fail("expected the crash")
        } catch (_: java.io.IOException) {
        }
        assertTrue(target.isFile)
        val result = run(io = crashAfterRename)
        assertComplete(result)
    }

    @Test
    fun aSourceFileThatVanishedIsSkippedNotFatal() {
        commit()
        assertTrue(File(plan[3].path).delete())
        val result = run()
        assertEquals(1, result["skippedFiles"])
        assertEquals(plan.size - 1, result["entries"])
        val zip = JobTestSupport.readZip(target)
        assertFalse(zip.containsKey(plan[3].name))
        assertArrayEquals(File(plan[4].path).readBytes(), zip[plan[4].name])
    }

    /** A source that gives [good] bytes, then an error, as a failing card does. */
    private fun failingAfter(good: Int, name: String, seekable: Boolean = true): JobIo {
        val bad = plan.single { it.name == name }.path
        val files = FileJobIo(seekable)
        return object : JobIo by files {
            override fun openEntry(path: String): InputStream? = if (path != bad) {
                files.openEntry(path)
            } else {
                object : InputStream() {
                    var left = good

                    override fun read(): Int = if (left-- > 0) 7 else throw IOException("EIO")

                    override fun read(b: ByteArray, off: Int, len: Int): Int {
                        if (left <= 0) throw IOException("EIO")
                        val n = minOf(left, len)
                        left -= n
                        return n
                    }
                }
            }
        }
    }

    private fun assertAllBut(name: String, result: Map<String, Any?>) {
        assertEquals(JobStore.STATUS_DONE, result["status"])
        assertEquals(1, result["skippedFiles"])
        val rest = expected() - name
        for (zip in listOf(JobTestSupport.readZip(target), JobTestSupport.readZipSequential(target))) {
            assertEquals(rest.keys.toList(), zip.keys.toList())
            for ((other, bytes) in rest) assertArrayEquals(other, bytes, zip[other])
        }
    }

    @Test
    fun aFileThatCannotBeReadIsSkippedAndTheRestIsWhole() {
        // At once, and after it had filled more than a buffer or two.
        for (good in listOf(0, 100 * 1024)) {
            JobTestSupport.writePlan(store, plan)
            val io = failingAfter(good, "Books/メロス/本.epub")
            commit(io)
            assertAllBut("Books/メロス/本.epub", run(io))
        }
    }

    @Test
    fun aTargetThatCannotSeekSkipsAFileThatFailsAtOnce() {
        val io = failingAfter(0, "Books/メロス/本.epub", seekable = false)
        commit(io)
        assertAllBut("Books/メロス/本.epub", run(io))
    }

    @Test
    fun aTargetThatCannotSeekKeepsWhatItHasOfAFileThatFailsLater() {
        val io = failingAfter(100 * 1024, "Books/メロス/本.epub", seekable = false)
        commit(io)
        val result = run(io)
        assertEquals(1, result["skippedFiles"])
        assertEquals(plan.size, result["entries"])
        val zip = JobTestSupport.readZipSequential(target)
        assertEquals(100 * 1024, zip["Books/メロス/本.epub"]!!.size)
        assertArrayEquals(expected()["Manga/漫画/001.jpg"], zip["Manga/漫画/001.jpg"])
    }

    @Test
    fun aSourceItsProviderRefusesIsSkipped() {
        val files = FileJobIo()
        val io = object : JobIo by files {
            override fun openEntry(path: String): InputStream? =
                if (path == plan[3].path) throw IllegalArgumentException("Missing file") else files.openEntry(path)
        }
        commit(io)
        assertAllBut(plan[3].name, run(io))
    }

    @Test
    fun aBackupWithoutItsDatabaseIsNoBackup() {
        val io = failingAfter(0, ZipLayout.DATABASE)
        store.writeSpec(io.createPartial(spec))
        assertEquals(FullBackupJobRunner.Outcome.Failed("io_error"), FullBackupJobRunner(store, io).run(store.readSpec()!!))
        assertFalse(target.exists())
    }

    @Test
    fun aFileShorterThanPlannedIsKeptButReported() {
        File(plan[3].path).writeBytes(ByteArray(10))
        commit()
        // Interrupted after that file: the count survives a resume.
        try {
            run(control = JobControl().apply { abortAfterBytes = 300 * 1024L + 100 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        val result = run()
        assertEquals(1, result["skippedFiles"])
        assertEquals(plan.size, result["entries"])
    }

    @Test
    fun filesMissingBeforeTheJobBeganAreReported() {
        spec = spec.copy(missingFiles = 12)
        commit()
        assertEquals(12, run()["skippedFiles"])
    }

    @Test
    fun aJobWhosePlanIsGoneWritesNothing() {
        commit()
        store.planFile.delete()
        assertEquals(FullBackupJobRunner.Outcome.Failed("bad_job"), FullBackupJobRunner(store, FileJobIo()).run(store.readSpec()!!))
        assertFalse(target.exists())
    }

    @Test
    fun aBatchThatLostItsCheckpointIsNotListedTwice() {
        commit()
        val writer = ResumableZipWriter(java.io.ByteArrayOutputStream(), 0L)
        val lines = plan.take(2).mapIndexed { i, e ->
            ZipJournal.entryLine(i, writer.add(e.name, e.mtime, e.level, File(e.path).inputStream()))
        }
        ZipJournal(store.journalFile).append(lines)
        val runner = FullBackupJobRunner(store, FileJobIo())
        assertEquals(JobStore.Recovery.Resume, runner.recover())
        try {
            run(control = JobControl().apply { abortAfterBytes = 200 * 1024 })
            fail("expected the abort")
        } catch (_: AbortedForTestException) {
        }
        assertComplete(run())
    }

    @Test
    fun cancelAndPauseSurfaceAsTheirExceptions() {
        commit()
        try {
            run(control = JobControl().apply { cancelled = true })
            fail("expected cancel")
        } catch (_: CancelledException) {
        }
        try {
            run(control = JobControl().apply { paused = true })
            fail("expected pause")
        } catch (_: PausedException) {
        }
        assertTrue(store.specFile.exists())
    }
}
