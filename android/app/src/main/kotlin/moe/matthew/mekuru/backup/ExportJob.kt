package moe.matthew.mekuru.backup

import java.io.IOException
import java.io.InputStream

/**
 * Streams the planned files into the partial document, checkpointing the
 * journal every [CHECKPOINT_BYTES] or [CHECKPOINT_ENTRIES], and finishes by
 * renaming the document. Re-running after any interruption converges:
 *
 * - no checkpoint yet: the partial is truncated to 0 and written from entry 0;
 * - a checkpoint: the partial is truncated to it and entries continue from
 *   `next` (a torn journal batch is dropped by [ZipJournal]);
 * - `finished` recorded: only the rename is left;
 * - partial gone (deleted by the user) or a target that cannot seek: a fresh
 *   partial is created and the archive starts over;
 * - a source that vanished or cannot be read (a deleted file, a revoked folder
 *   grant, a failing card): counted as skipped, never fatal, unless a restore
 *   could do nothing without it ([ZipLayout.REQUIRED]);
 * - a source shorter than planned: kept, and counted with them. So is what
 *   could be read of one that fails halfway, where the target cannot seek
 *   back to before it.
 *
 * Throws [CancelledException] / [PausedException] / [AbortedForTestException]
 * through from [JobControl.gate]; the service decides what to do with the
 * files in each case.
 */
class ExportJob(
    private val store: JobStore,
    initialSpec: JobSpec,
    private val io: JobIo,
    private val control: JobControl,
    private val checkpointBytes: Long = CHECKPOINT_BYTES,
    private val checkpointEntries: Int = CHECKPOINT_ENTRIES,
) {
    var spec: JobSpec = initialSpec
        private set

    fun run(): Map<String, Any?> {
        val plan = store.readPlan()
        val journal = ZipJournal(store.journalFile)
        var state = journal.parseExport()
        control.done = state.done
        control.phase = JobControl.PHASE_WRITING

        var entries = state.records.size
        var skipped = state.skipped
        var outputBytes = state.finishedBytes

        if (!state.finished) {
            var sink = io.openSink(spec)
            val canResume = sink != null && sink.seekable && sink.size() >= state.ckptOffset
            if (sink == null || (state.ckptOffset > 0 && !canResume)) {
                sink?.close()
                spec = io.createPartial(spec)
                store.writeSpec(spec)
                journal.reset()
                state = ZipJournal.ExportState.EMPTY
                entries = 0
                skipped = 0
                control.done = 0
                sink = io.openSink(spec) ?: throw JobFailedException("target_unavailable")
            }
            sink.use { s ->
                if (s.seekable) s.truncateTo(state.ckptOffset)
                var writer = ResumableZipWriter(s.stream, state.ckptOffset)
                val records = ArrayList(state.records)
                val pending = ArrayList<String>()
                var sinceCheckpoint = 0L
                var index = state.next

                fun checkpoint() {
                    s.sync()
                    pending.add(ZipJournal.ckptLine(writer.offset, index, control.done))
                    journal.append(pending)
                    pending.clear()
                    sinceCheckpoint = 0L
                }

                /** The entry as written, or null when its source cannot be read: then no byte of it stays. */
                fun write(entry: PlanEntry): ResumableZipWriter.EntryRecord? {
                    val source = try {
                        io.openEntry(entry.path)
                    } catch (_: Exception) {
                        // Not only IOException: for a file deleted under a folder
                        // grant, Android's provider throws IllegalArgumentException.
                        null
                    } ?: return null
                    val base = control.done
                    val start = writer.offset
                    return try {
                        (if (s.seekable) source else EndsOnErrorInputStream(source)).use { stream ->
                            writer.add(
                                entry.name,
                                entry.mtime,
                                entry.level,
                                stream,
                                onBytes = { control.done = base + it },
                                gate = control::gate,
                            )
                        }
                    } catch (_: SourceReadException) {
                        if (writer.offset > start) {
                            s.stream.flush()
                            s.truncateTo(start)
                            writer = ResumableZipWriter(s.stream, start)
                        }
                        control.done = base
                        null
                    }
                }

                while (index < plan.size) {
                    control.gate()
                    val entry = plan[index]
                    val record = write(entry)
                    if (record == null || record.size < entry.size) {
                        if (entry.name in ZipLayout.REQUIRED) throw JobFailedException("io_error")
                        skipped++
                        pending.add(ZipJournal.skipLine(index))
                    }
                    if (record != null) {
                        records.add(record)
                        entries++
                        pending.add(ZipJournal.entryLine(index, record))
                        sinceCheckpoint += record.size
                    }
                    index++
                    if (sinceCheckpoint >= checkpointBytes || pending.size >= checkpointEntries) checkpoint()
                }
                checkpoint()
                control.phase = JobControl.PHASE_FINISHING
                writer.finish(records)
                s.sync()
                outputBytes = writer.offset
                journal.append(listOf(ZipJournal.finishedLine(outputBytes)))
            }
        }

        val finalized = io.finalizePartial(spec)
        val result = JobStore.resultDone(
            JobSpec.KIND_EXPORT,
            mapOf(
                "location" to finalized.location,
                "bytes" to outputBytes,
                "entries" to entries,
                "skippedFiles" to skipped + spec.missingFiles,
                "renamed" to finalized.renamed,
            ),
        )
        store.writeResult(result)
        store.clearJobFiles()
        return result
    }

    /** Ends where [source] fails, once it has given anything. */
    private class EndsOnErrorInputStream(private val source: InputStream) : InputStream() {
        private var started = false

        override fun read(): Int = throw UnsupportedOperationException("read a buffer")

        override fun read(b: ByteArray, off: Int, len: Int): Int = try {
            source.read(b, off, len).also { started = true }
        } catch (e: IOException) {
            if (started) -1 else throw e
        }

        override fun close() = source.close()
    }

    companion object {
        const val CHECKPOINT_BYTES = 64L shl 20
        const val CHECKPOINT_ENTRIES = 500
    }
}
