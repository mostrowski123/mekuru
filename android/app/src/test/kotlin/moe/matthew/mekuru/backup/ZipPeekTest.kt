package moe.matthew.mekuru.backup

import java.io.ByteArrayInputStream
import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.rules.TemporaryFolder

class ZipPeekTest {
    @get:Rule
    val tmp = TemporaryFolder()

    private fun archive(): ByteArray = JobTestSupport.buildArchive(
        tmp.newFile("a.zip"),
        listOf(
            "manifest.json" to "{\"format\":1}".toByteArray(),
            "Books/x/big.jpg" to ByteArray(100 * 1024) { it.toByte() },
        ),
    ).readBytes()

    @Test
    fun peekTellsJsonFromAZipWithoutTheEntry() {
        val notZip = ZipPeek.peek(ByteArrayInputStream("{\"version\":1}".toByteArray()), "manifest.json")
        assertFalse(notZip.isZip)
        assertNull(notZip.text)

        val zip = archive()
        val missing = ZipPeek.peek(ByteArrayInputStream(zip), "other.json")
        assertTrue(missing.isZip)
        assertNull(missing.text)
        assertEquals("{\"format\":1}", ZipPeek.peek(ByteArrayInputStream(zip), "manifest.json").text)
    }

    @Test
    fun readEntryTextNeedsOnlyTheHeadOfTheStream() {
        val zip = archive()
        val truncated = zip.copyOf(zip.size / 2)
        assertEquals("{\"format\":1}", ZipPeek.readEntryText(ByteArrayInputStream(truncated), "manifest.json"))
        assertNull(ZipPeek.readEntryText(ByteArrayInputStream(zip), "Books/x/big.jpg", maxBytes = 1024))
    }

    /** About 200 bytes a book: 1 MiB was full at some 5,500 books. */
    @Test
    fun theManifestOfAHugeLibraryIsRead() {
        val text = "x".repeat(200 * 50_000)
        val zip = JobTestSupport.buildArchive(File(tmp.root, "huge.zip"), listOf(ZipLayout.MANIFEST to text.toByteArray()))
        assertEquals(text.length, ZipPeek.peek(zip.inputStream(), ZipLayout.MANIFEST).text?.length)
    }

    @Test
    fun endRecordDistinguishesAFinishedArchiveFromATruncatedOne() {
        val zip = archive()
        assertNotNull(ZipIndex.offset(zip.copyOfRange(zip.size - 100, zip.size)))
        assertNull(ZipIndex.offset(zip.copyOf(zip.size - 22)))
        assertNull(ZipIndex.offset(ByteArray(3)))
    }
}
