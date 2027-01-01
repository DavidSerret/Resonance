"""Downloads the 2012 dataset (2.1 GB) from CERN Open Data.

The file comes in pieces, several at a time, because the server limits the
speed of each connection. Running it again only asks for the missing pieces.
"""

import http.client
import time
import urllib.request
import zlib
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

NAME = "Run2012BC_DoubleMuParked_Muons.root"
# The link in the page of the record ignores requests for a part of the file.
# This is the same file in the same portal, and it can be resumed.
URL = (
    "https://opendata.cern.ch/eos/opendata/cms/derived-data/"
    f"AOD2NanoAODOutreachTool/{NAME}"
)
# Size and checksum published in the record.
SIZE = 2_244_449_133
ADLER32 = 0x1FA61ACA

DATA_FILE = Path(__file__).parent / "data" / NAME
PIECES = DATA_FILE.parent / "pieces"
PIECE = 16 << 20  # 16 MB
CONNECTIONS = 8
BLOCK = 1 << 20


def download_piece(index):
    path = PIECES / f"{index:04d}"
    start = index * PIECE
    end = min(start + PIECE, SIZE) - 1
    if path.exists():
        return
    request = urllib.request.Request(URL, headers={"Range": f"bytes={start}-{end}"})
    for attempt in range(5):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                # 206 means that the server sends only the part we want.
                if response.status != 206:
                    raise OSError("The server sent the whole file")
                data = response.read()
            if len(data) != end - start + 1:
                raise OSError("Incomplete piece")
            # The final name appears only when the piece is complete.
            temporary = path.with_suffix(".tmp")
            temporary.write_bytes(data)
            temporary.replace(path)
            return
        except (OSError, http.client.HTTPException):
            if attempt == 4:
                raise
            time.sleep(5)


def download():
    PIECES.mkdir(parents=True, exist_ok=True)
    count = -(-SIZE // PIECE)  # rounded up
    with ThreadPoolExecutor(CONNECTIONS) as pool:
        jobs = [pool.submit(download_piece, i) for i in range(count)]
        for done, job in enumerate(as_completed(jobs), start=1):
            job.result()  # raises the error of the piece, if any
            print(f"\r{done / count:6.1%}", end="", flush=True)
    print()

    with open(DATA_FILE, "wb") as file:
        for i in range(count):
            file.write((PIECES / f"{i:04d}").read_bytes())
    check()
    for piece in PIECES.iterdir():
        piece.unlink()
    PIECES.rmdir()


def check():
    size = DATA_FILE.stat().st_size
    if size != SIZE:
        raise RuntimeError(f"Wrong size: {size:,} bytes instead of {SIZE:,}")
    checksum = 1
    with open(DATA_FILE, "rb") as file:
        while block := file.read(BLOCK):
            checksum = zlib.adler32(block, checksum)
    if checksum != ADLER32:
        raise RuntimeError("Wrong checksum: delete the file and try again")


if __name__ == "__main__":
    if not DATA_FILE.exists() or DATA_FILE.stat().st_size != SIZE:
        download()
    check()
    print(f"{DATA_FILE.name}: {SIZE:,} bytes, checksum correct")
