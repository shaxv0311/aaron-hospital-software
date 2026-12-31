# Render the first synthetic preview page using the Windows printing plugin.
import ctypes as c
from pathlib import Path
import struct
import sys
import zlib

path = Path(sys.argv[1])
dll = Path('build/windows/x64/pdfium-src/bin/pdfium.dll').resolve()
lib = c.CDLL(str(dll))
lib.FPDF_InitLibrary()
lib.FPDF_LoadDocument.restype = lib.FPDF_LoadPage.restype = c.c_void_p
lib.FPDFBitmap_CreateEx.restype = c.c_void_p
doc = c.c_void_p(lib.FPDF_LoadDocument(str(path).encode(), None))
assert doc.value, 'Cannot open preview'
page = c.c_void_p(lib.FPDF_LoadPage(doc, 0))
assert page.value, 'Missing first page'
w, h = 850, 1202
pixels = (c.c_ubyte * (w * h * 4))()
bitmap = c.c_void_p(lib.FPDFBitmap_CreateEx(w, h, 4, pixels, w * 4))
assert bitmap.value
lib.FPDFBitmap_FillRect(bitmap, 0, 0, w, h, -1)
lib.FPDF_RenderPageBitmap(bitmap, page, 0, 0, w, h, 0, 0x10)
rgba = bytes(pixels)
path.with_suffix('.rgba').write_bytes(rgba)


def chunk(tag, data):
    return (struct.pack('>I', len(data)) + tag + data
            + struct.pack('>I', zlib.crc32(tag + data)))


rows = b''.join(bytes(1) + rgba[i:i+w*4] for i in range(0, len(rgba), w*4))
path.with_name('preview_00.png').write_bytes(
    bytes.fromhex('89504e470d0a1a0a')
    + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
    + chunk(b'IDAT', zlib.compress(rows)) + chunk(b'IEND', b''))
lib.FPDFBitmap_Destroy(bitmap)
lib.FPDF_ClosePage(page)
lib.FPDF_CloseDocument(doc)
lib.FPDF_DestroyLibrary()
