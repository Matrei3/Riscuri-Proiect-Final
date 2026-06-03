from io import BytesIO
from typing import List
import openpyxl
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

MONTHS_RO = {
    1: "Ianuarie", 2: "Februarie", 3: "Martie", 4: "Aprilie",
    5: "Mai", 6: "Iunie", 7: "Iulie", 8: "August",
    9: "Septembrie", 10: "Octombrie", 11: "Noiembrie", 12: "Decembrie",
}

HEADER_FILL = PatternFill("solid", fgColor="1F4E79")
HEADER_FONT = Font(bold=True, color="FFFFFF", size=11)
ALT_FILL = PatternFill("solid", fgColor="D6E4F0")
UNPAID_FILL = PatternFill("solid", fgColor="FDECEA")
TOTAL_FILL = PatternFill("solid", fgColor="E8F5E9")
BORDER = Border(
    left=Side(style="thin"), right=Side(style="thin"),
    top=Side(style="thin"), bottom=Side(style="thin"),
)
CENTER = Alignment(horizontal="center", vertical="center")
RIGHT = Alignment(horizontal="right", vertical="center")


def generate_monthly_report(bills: List[dict], month: int, year: int) -> BytesIO:
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = f"{MONTHS_RO.get(month, month)} {year}"

    # Title
    ws.merge_cells("A1:I1")
    title_cell = ws["A1"]
    title_cell.value = f"Situatie intretinere {MONTHS_RO.get(month, month)} {year}"
    title_cell.font = Font(bold=True, size=14, color="1F4E79")
    title_cell.alignment = Alignment(horizontal="center", vertical="center")
    ws.row_dimensions[1].height = 28

    # Headers
    headers = [
        "Nr. Apt.", "Proprietar", "Consum Apa (m³)",
        "Apa (RON)", "Gaz (RON)", "Comune (RON)",
        "TOTAL (RON)", "Platit", "Data platii",
    ]
    for col, h in enumerate(headers, start=1):
        cell = ws.cell(row=2, column=col, value=h)
        cell.font = HEADER_FONT
        cell.fill = HEADER_FILL
        cell.alignment = CENTER
        cell.border = BORDER

    ws.row_dimensions[2].height = 20

    total_water = total_gas = total_common = total_all = 0.0

    for row_idx, bill in enumerate(bills, start=3):
        fill = UNPAID_FILL if not bill["paid"] else (ALT_FILL if row_idx % 2 == 0 else PatternFill())
        values = [
            bill.get("apartment_number", ""),
            bill.get("owner_name", ""),
            bill.get("water_consumption", 0.0),
            bill.get("water_amount", 0.0),
            bill.get("gas_amount", 0.0),
            bill.get("common_amount", 0.0),
            bill.get("total_amount", 0.0),
            "DA" if bill["paid"] else "NU",
            str(bill["paid_date"]) if bill.get("paid_date") else "-",
        ]
        for col, val in enumerate(values, start=1):
            cell = ws.cell(row=row_idx, column=col, value=val)
            cell.fill = fill
            cell.border = BORDER
            cell.alignment = RIGHT if isinstance(val, float) else CENTER

        total_water += bill.get("water_amount", 0.0)
        total_gas += bill.get("gas_amount", 0.0)
        total_common += bill.get("common_amount", 0.0)
        total_all += bill.get("total_amount", 0.0)

    # Totals row
    total_row = len(bills) + 3
    ws.cell(row=total_row, column=1, value="TOTAL").font = Font(bold=True)
    ws.cell(row=total_row, column=1).alignment = CENTER

    for col, val in [(4, total_water), (5, total_gas), (6, total_common), (7, total_all)]:
        cell = ws.cell(row=total_row, column=col, value=round(val, 2))
        cell.font = Font(bold=True)
        cell.fill = TOTAL_FILL
        cell.border = BORDER
        cell.alignment = RIGHT

    for col in range(1, 10):
        cell = ws.cell(row=total_row, column=col)
        cell.fill = TOTAL_FILL
        cell.border = BORDER

    # Restante section
    unpaid = [b for b in bills if not b["paid"]]
    if unpaid:
        restante_row = total_row + 2
        ws.cell(row=restante_row, column=1, value="RESTANTE").font = Font(bold=True, color="C0392B")

        restante_header_row = restante_row + 1
        for col, h in enumerate(["Nr. Apt.", "Proprietar", "Suma (RON)", "Scadenta"], start=1):
            cell = ws.cell(row=restante_header_row, column=col, value=h)
            cell.font = Font(bold=True, color="FFFFFF")
            cell.fill = PatternFill("solid", fgColor="C0392B")
            cell.alignment = CENTER
            cell.border = BORDER

        for i, bill in enumerate(unpaid, start=restante_header_row + 1):
            for col, val in enumerate([
                bill.get("apartment_number", ""),
                bill.get("owner_name", ""),
                bill.get("total_amount", 0.0),
                str(bill.get("due_date", "-")),
            ], start=1):
                cell = ws.cell(row=i, column=col, value=val)
                cell.fill = UNPAID_FILL
                cell.border = BORDER
                cell.alignment = RIGHT if isinstance(val, float) else CENTER

    # Column widths
    col_widths = [10, 25, 16, 12, 12, 12, 14, 8, 14]
    for col, width in enumerate(col_widths, start=1):
        ws.column_dimensions[get_column_letter(col)].width = width

    ws.freeze_panes = "A3"

    output = BytesIO()
    wb.save(output)
    output.seek(0)
    return output
