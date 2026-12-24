package moe.matthew.mekuru.backup

import java.io.BufferedInputStream
import java.io.InputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.zip.ZipInputStream

/** The list of contents at the end of a zip. */
object ZipIndex {
    /**
     * Where in the file the index starts, going by [tail] (the last
     * [ZipPeek.END_RECORD_TAIL] bytes of a zip, or all of a shorter one).
     * Null without an end record: the file was cut short.
     */
    fun offset(tail: ByteArray): Long? {
        val bytes = ByteBuffer.wrap(tail).order(ByteOrder.LITTLE_ENDIAN)
        val at = (tail.size - END_SIZE downTo 0).firstOrNull { bytes.getInt(it) == END_SIGNATURE } ?: return null
        val wide = at - ZIP64_LOCATOR_SIZE - ZIP64_END_SIZE
        return if (wide >= 0 && bytes.getInt(wide) == ZIP64_END_SIGNATURE) {
            bytes.getLong(wide + 48)
        } else {
            bytes.getInt(at + 16).toLong() and 0xFFFFFFFFL
        }
    }

    private const val END_SIGNATURE = 0x06054b50
    private const val END_SIZE = 22
    private const val ZIP64_END_SIGNATURE = 0x06064b50
    private const val ZIP64_END_SIZE = 56
    private const val ZIP64_LOCATOR_SIZE = 20
}

/**
 * A `ZipInputStream` that can tell the end of the archive from damage: it
 * takes the first header it does not recognise for the end, and drops
 * everything behind a damaged one without a word.
 */
class CheckedZipInputStream private constructor(private val source: TailInputStream) :
    ZipInputStream(BufferedInputStream(source, 1 shl 20)) {
    constructor(input: InputStream) : this(TailInputStream(input, ZipPeek.END_RECORD_TAIL))

    /**
     * Call once `nextEntry` returned null: reads on to the end of the file and
     * returns whether the entries had stopped where the index starts.
     *
     * The position decides, not the names in the index: an export that was
     * interrupted while saving its progress can list a file twice, or one
     * that was gone when it resumed, and such a backup is whole. [gate] runs
     * before every read and may throw to stop.
     */
    fun endedAtIndex(gate: () -> Unit): Boolean {
        val buffer = ByteArray(1 shl 16)
        var rest = 0L
        while (true) {
            gate()
            val n = `in`.read(buffer)
            if (n < 0) break
            rest += n
        }
        val index = ZipIndex.offset(source.tail()) ?: return false
        // The header that ended it is read already, and is no longer than an
        // index entry's. 32 bits: without ZIP64 records an offset wraps there.
        return ((source.count - rest - index) and 0xFFFFFFFFL) in 1..INDEX_ENTRY_SIZE
    }

    private companion object {
        const val INDEX_ENTRY_SIZE = 46L
    }
}

/** Counts what is read through it and remembers the last [size] bytes, as a source may not seek. */
class TailInputStream(private val input: InputStream, private val size: Int) : InputStream() {
    private val kept = ByteArray(size)
    private var length = 0

    var count = 0L
        private set

    fun tail(): ByteArray = kept.copyOf(length)

    override fun read(): Int {
        val one = ByteArray(1)
        return if (read(one, 0, 1) < 0) -1 else one[0].toInt() and 0xFF
    }

    override fun read(b: ByteArray, off: Int, len: Int): Int {
        val n = input.read(b, off, len)
        if (n <= 0) return n
        val fresh = minOf(n, size)
        val old = minOf(length, size - fresh)
        System.arraycopy(kept, length - old, kept, 0, old)
        System.arraycopy(b, off + n - fresh, kept, old, fresh)
        length = old + fresh
        count += n
        return n
    }

    override fun close() = input.close()
}
