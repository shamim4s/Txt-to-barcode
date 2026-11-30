\# Code 128 Barcode PDF Generator



A lightweight Windows utility that reads barcode values from `data.txt` and generates an A4 PDF containing Code 128 barcodes.



The generator is written in PowerShell and .NET. It does \*\*not\*\* require Python, pip, ReportLab, or third-party PowerShell modules.



\## Features



\- Reads multiple values from `data.txt`.

\- Accepts values separated by tabs, spaces, commas, semicolons, or line breaks.

\- Generates \*\*Code 128 Subset B\*\* barcodes with checksum and stop symbols.

\- Places barcodes in a two-column A4 layout.

\- Creates additional PDF pages automatically when needed.

\- Draws barcode bars as vector rectangles rather than embedded barcode images.

\- Prints the corresponding value beneath each barcode as selectable PDF text.

\- Includes a BAT launcher for convenient double-click execution.

\- The BAT launcher uses `pushd`, so it can also run from a Windows network share (UNC path).



\## Project files



Keep these files together in one folder:



```text

texttobarcode/

├── data.txt

├── Create-Code128-PDF-Fixed.ps1

├── Generate-Barcodes-Fixed.bat

└── barcodes.pdf                  # Generated when the tool runs

```



\### File descriptions



| File | Description |

|---|---|

| `data.txt` | Input file containing the values to encode. |

| `Create-Code128-PDF-Fixed.ps1` | Main PowerShell script. Reads the input, builds Code 128 barcodes, and writes the PDF. |

| `Generate-Barcodes-Fixed.bat` | Windows batch launcher. Runs the PowerShell script from the same folder. |

| `barcodes.pdf` | Generated output PDF. It is recreated when the script runs. |



\## Requirements



\- Windows 10 or Windows 11.

\- Windows PowerShell 5.1 or later, or a compatible PowerShell version.

\- Permission to read the project folder and create or overwrite `barcodes.pdf`.



No additional software or modules are required.



\## Quick start



1\. Download or clone this repository.

2\. Put your barcode values in `data.txt`.

3\. Keep the `.ps1` and `.bat` files in the same folder as `data.txt`.

4\. Double-click `Generate-Barcodes-Fixed.bat`.

5\. Find the generated `barcodes.pdf` in the project folder.



You can also run the PowerShell script directly from a PowerShell window:



```powershell

powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\\Create-Code128-PDF-Fixed.ps1"

```



Run that command after changing the current directory to the project folder.



\## Preparing `data.txt`



Put one barcode value per line, or separate values with tabs, spaces, commas, or semicolons.



Example:



```text

4047808002504

4047808002511

4047808002528

4047808002535

4047808002542

```



A tab-separated input is also supported:



```text

4047808002504    4047808002511    4047808002528

4047808002535    4047808002542

```



The script treats each separated item as a separate barcode. Empty entries are ignored.



\### Supported characters and limitations



\- The current implementation uses \*\*Code 128 Subset B\*\*.

\- Each value must contain printable ASCII characters from character code 32 through 126.

\- Values are split on whitespace, commas, and semicolons. Therefore, a value cannot contain embedded spaces with this input format.

\- Non-ASCII characters and control characters are not supported by the current implementation.

\- Numeric values are read as text, so leading zeros are preserved.



\## Output PDF



The script creates:



```text

barcodes.pdf

```



The PDF uses:



\- A4 page size.

\- Two columns of barcode labels.

\- Automatic page creation for larger input files.

\- A light-gray outline around each label.

\- Vector barcode bars.

\- Human-readable text below each barcode.



Because the bars are vector shapes, they can be scaled without the pixelation associated with raster barcode images. The barcode bars can be edited in vector-capable PDF software, and the printed value is selectable text. The PDF is not a source project with each barcode stored as a separate named object.



\## Running from a network folder



If the project is stored on a network share, for example:



```text

\\\\SUMI-PC\\Users\\Public\\Downloads\\texttobarcode

```



run the BAT file by double-clicking it in File Explorer.



The BAT file uses the Windows `pushd` command. This temporarily maps the UNC folder to a drive letter so CMD can work from that location. Do not remove the `pushd` / `popd` commands if you need network-share support.



\## Troubleshooting



\### `data.txt was not found beside this script`



Make sure `data.txt` is in the same folder as `Create-Code128-PDF-Fixed.ps1`.



\### `No barcode values found in data.txt`



Check that `data.txt` is not empty and contains values separated by supported delimiters.



\### `contains a character outside printable ASCII`



The current script supports printable ASCII only (32–126). Remove unsupported characters or adapt the encoding logic if your data requires a different Code 128 character set.



\### The BAT window says the PowerShell script cannot be found



Make sure the BAT file and `Create-Code128-PDF-Fixed.ps1` are in the same folder. Keep the script filename exactly as shown.



\### The PDF does not open



Delete the existing `barcodes.pdf` and run the BAT file again. If the problem continues, keep the command-window error text and share it when reporting the issue.



\### The network path warning appears



Launch the BAT file directly from File Explorer. The included `pushd` command is intended to handle UNC paths. If access is denied, check your network-share permissions.



\## Customization



The layout and barcode dimensions are defined near the top of the layout section in `Create-Code128-PDF-Fixed.ps1`:



\- `$cols` — number of columns.

\- `$labelH` — label height in PDF points.

\- `$barH` — barcode bar height.

\- `$moduleW` — base width of a barcode module.

\- `$mx`, `$mt` — page margins.

\- `$gx`, `$gy` — horizontal and vertical gaps.



Changing these values affects the layout and print dimensions. Always test-scanning printed barcodes after making size changes.



\## Barcode verification



Before using the generated labels operationally:



1\. Open `barcodes.pdf` and check that all expected labels are present.

2\. Print a test page at \*\*100% / Actual Size\*\* (avoid "Fit to page" if exact dimensions matter).

3\. Scan several printed barcodes with the intended scanner.

4\. Confirm that the decoded values exactly match the source values in `data.txt`.



Barcode readability depends on printer quality, print scaling, label stock, scanner capability, and the size of the encoded data.



\## License



Add your preferred open-source license before publishing this repository. No license is specified by this project documentation.



