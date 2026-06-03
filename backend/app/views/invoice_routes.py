from typing import List
from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.schemas.water_index import WaterIndexCreate, WaterIndexOut
from app.schemas.gas_invoice import GasInvoiceCreate, GasInvoiceOut
from app.schemas.monthly_bill import MonthlyBillOut, MonthlyBillUpdate, BillGenerateRequest
from app.controllers import invoice_controller as ctrl
from app.controllers.auth_controller import get_current_user
from app.utils.excel_export import generate_monthly_report

router = APIRouter(prefix="/api/invoices", tags=["invoices"])


@router.get("/water", response_model=List[WaterIndexOut])
def list_water_indexes(month: int, year: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    indexes = ctrl.get_water_indexes(db, month, year)
    return [
        WaterIndexOut(
            id=wi.id,
            apartment_id=wi.apartment_id,
            month=wi.month,
            year=wi.year,
            previous_index=wi.previous_index,
            current_index=wi.current_index,
            consumption=wi.consumption,
        )
        for wi in indexes
    ]


@router.post("/water", response_model=WaterIndexOut)
def upsert_water_index(data: WaterIndexCreate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    wi = ctrl.upsert_water_index(db, data)
    return WaterIndexOut(
        id=wi.id,
        apartment_id=wi.apartment_id,
        month=wi.month,
        year=wi.year,
        previous_index=wi.previous_index,
        current_index=wi.current_index,
        consumption=wi.consumption,
    )


@router.get("/gas", response_model=GasInvoiceOut)
def get_gas_invoice(month: int, year: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    gi = ctrl.get_gas_invoice(db, month, year)
    if not gi:
        return GasInvoiceOut(id=0, month=month, year=year, total_amount=0.0)
    return gi


@router.post("/gas", response_model=GasInvoiceOut)
def upsert_gas_invoice(data: GasInvoiceCreate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    return ctrl.upsert_gas_invoice(db, data)


@router.post("/generate", response_model=List[MonthlyBillOut])
def generate_bills(data: BillGenerateRequest, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    bills = ctrl.generate_bills(db, data.month, data.year)
    result = []
    for b in bills:
        apt = b.apartment
        result.append(MonthlyBillOut(
            id=b.id,
            apartment_id=b.apartment_id,
            month=b.month,
            year=b.year,
            water_consumption=b.water_consumption,
            water_amount=b.water_amount,
            gas_amount=b.gas_amount,
            common_amount=b.common_amount,
            total_amount=b.total_amount,
            paid=b.paid,
            paid_date=b.paid_date,
            due_date=b.due_date,
            reminder_sent=b.reminder_sent,
            apartment_number=apt.number if apt else None,
            owner_name=apt.owner_name if apt else None,
        ))
    return result


@router.get("/bills", response_model=List[MonthlyBillOut])
def list_bills(month: int, year: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    bills = ctrl.get_bills(db, month, year)
    return [MonthlyBillOut(**b) for b in bills]


@router.patch("/bills/{bill_id}", response_model=MonthlyBillOut)
def update_bill(bill_id: int, data: MonthlyBillUpdate, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    bill = ctrl.update_bill(db, bill_id, data)
    apt = bill.apartment
    return MonthlyBillOut(
        id=bill.id,
        apartment_id=bill.apartment_id,
        month=bill.month,
        year=bill.year,
        water_consumption=bill.water_consumption,
        water_amount=bill.water_amount,
        gas_amount=bill.gas_amount,
        common_amount=bill.common_amount,
        total_amount=bill.total_amount,
        paid=bill.paid,
        paid_date=bill.paid_date,
        due_date=bill.due_date,
        reminder_sent=bill.reminder_sent,
        apartment_number=apt.number if apt else None,
        owner_name=apt.owner_name if apt else None,
    )


@router.get("/export/excel")
def export_excel(month: int, year: int, db: Session = Depends(get_db), _: User = Depends(get_current_user)):
    bills = ctrl.get_bills(db, month, year)
    output = generate_monthly_report(bills, month, year)
    filename = f"intretinere_{year}_{month:02d}.xlsx"
    return StreamingResponse(
        output,
        media_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        headers={"Content-Disposition": f"attachment; filename={filename}"},
    )
