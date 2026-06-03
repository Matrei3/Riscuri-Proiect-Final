from datetime import date, datetime
from typing import List, Optional
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from app.models.apartment import Apartment
from app.models.monthly_bill import MonthlyBill
from app.models.water_index import WaterIndex
from app.models.gas_invoice import GasInvoice
from app.models.app_settings import AppSettings
from app.schemas.water_index import WaterIndexCreate, WaterIndexUpdate
from app.schemas.gas_invoice import GasInvoiceCreate, GasInvoiceUpdate
from app.schemas.monthly_bill import MonthlyBillUpdate


# ── Water Index ──────────────────────────────────────────────────────────────

def get_water_indexes(db: Session, month: int, year: int) -> List[WaterIndex]:
    return (
        db.query(WaterIndex)
        .filter(WaterIndex.month == month, WaterIndex.year == year)
        .all()
    )


def upsert_water_index(db: Session, data: WaterIndexCreate) -> WaterIndex:
    existing = (
        db.query(WaterIndex)
        .filter(
            WaterIndex.apartment_id == data.apartment_id,
            WaterIndex.month == data.month,
            WaterIndex.year == data.year,
        )
        .first()
    )
    if existing:
        existing.previous_index = data.previous_index
        existing.current_index = data.current_index
        db.commit()
        db.refresh(existing)
        return existing

    wi = WaterIndex(**data.model_dump())
    db.add(wi)
    db.commit()
    db.refresh(wi)
    return wi


# ── Gas Invoice ───────────────────────────────────────────────────────────────

def get_gas_invoice(db: Session, month: int, year: int) -> Optional[GasInvoice]:
    return (
        db.query(GasInvoice)
        .filter(GasInvoice.month == month, GasInvoice.year == year)
        .first()
    )


def upsert_gas_invoice(db: Session, data: GasInvoiceCreate) -> GasInvoice:
    existing = get_gas_invoice(db, data.month, data.year)
    if existing:
        existing.total_amount = data.total_amount
        db.commit()
        db.refresh(existing)
        return existing

    gi = GasInvoice(**data.model_dump())
    db.add(gi)
    db.commit()
    db.refresh(gi)
    return gi


# ── Bill Generation ───────────────────────────────────────────────────────────

def generate_bills(db: Session, month: int, year: int) -> List[MonthlyBill]:
    apartments = db.query(Apartment).all()
    if not apartments:
        raise HTTPException(status_code=400, detail="Nu exista apartamente inregistrate")

    app_settings = db.query(AppSettings).first()
    if not app_settings:
        app_settings = AppSettings()
        db.add(app_settings)
        db.commit()
        db.refresh(app_settings)

    nr_apartments = len(apartments)

    gas_inv = get_gas_invoice(db, month, year)
    gas_per_apt = (gas_inv.total_amount / nr_apartments) if gas_inv else 0.0

    from app.controllers.supplier_controller import total_active_monthly
    common_total = total_active_monthly(db)
    common_per_apt = common_total / nr_apartments if nr_apartments > 0 else 0.0

    due_date = date(year, month, app_settings.due_day_of_month)

    bills = []
    for apt in apartments:
        wi = (
            db.query(WaterIndex)
            .filter(
                WaterIndex.apartment_id == apt.id,
                WaterIndex.month == month,
                WaterIndex.year == year,
            )
            .first()
        )
        consumption = wi.consumption if wi else 0.0
        water_amount = consumption * app_settings.water_price_per_m3

        total = round(water_amount + gas_per_apt + common_per_apt, 2)

        existing = (
            db.query(MonthlyBill)
            .filter(
                MonthlyBill.apartment_id == apt.id,
                MonthlyBill.month == month,
                MonthlyBill.year == year,
            )
            .first()
        )
        if existing:
            existing.water_consumption = consumption
            existing.water_amount = round(water_amount, 2)
            existing.gas_amount = round(gas_per_apt, 2)
            existing.common_amount = round(common_per_apt, 2)
            existing.total_amount = total
            existing.due_date = due_date
            bills.append(existing)
        else:
            bill = MonthlyBill(
                apartment_id=apt.id,
                month=month,
                year=year,
                water_consumption=consumption,
                water_amount=round(water_amount, 2),
                gas_amount=round(gas_per_apt, 2),
                common_amount=round(common_per_apt, 2),
                total_amount=total,
                due_date=due_date,
            )
            db.add(bill)
            bills.append(bill)

    db.commit()
    for b in bills:
        db.refresh(b)
    return bills


# ── Bill Queries ──────────────────────────────────────────────────────────────

def get_bills(db: Session, month: int, year: int) -> List[dict]:
    bills = (
        db.query(MonthlyBill)
        .filter(MonthlyBill.month == month, MonthlyBill.year == year)
        .all()
    )
    result = []
    for b in bills:
        apt = db.query(Apartment).filter(Apartment.id == b.apartment_id).first()
        result.append({
            "id": b.id,
            "apartment_id": b.apartment_id,
            "month": b.month,
            "year": b.year,
            "water_consumption": b.water_consumption,
            "water_amount": b.water_amount,
            "gas_amount": b.gas_amount,
            "common_amount": b.common_amount,
            "total_amount": b.total_amount,
            "paid": b.paid,
            "paid_date": b.paid_date,
            "due_date": b.due_date,
            "reminder_sent": b.reminder_sent,
            "apartment_number": apt.number if apt else None,
            "owner_name": apt.owner_name if apt else None,
        })
    return sorted(result, key=lambda x: x["apartment_number"] or "")


def update_bill(db: Session, bill_id: int, data: MonthlyBillUpdate) -> MonthlyBill:
    bill = db.query(MonthlyBill).filter(MonthlyBill.id == bill_id).first()
    if not bill:
        raise HTTPException(status_code=404, detail="Factura nu a fost gasita")
    for field, value in data.model_dump(exclude_unset=True).items():
        setattr(bill, field, value)
    db.commit()
    db.refresh(bill)
    return bill


def get_overdue_unpaid_bills(db: Session) -> List[dict]:
    from app.models.app_settings import AppSettings
    app_settings = db.query(AppSettings).first()
    reminder_days = app_settings.reminder_days if app_settings else 30

    today = date.today()
    bills = (
        db.query(MonthlyBill)
        .filter(MonthlyBill.paid == False, MonthlyBill.reminder_sent == False)
        .all()
    )

    overdue = []
    for b in bills:
        if b.due_date and (today - b.due_date).days >= reminder_days:
            apt = db.query(Apartment).filter(Apartment.id == b.apartment_id).first()
            if apt and apt.email:
                overdue.append({"bill": b, "apartment": apt})
    return overdue


def mark_reminder_sent(db: Session, bill_id: int):
    bill = db.query(MonthlyBill).filter(MonthlyBill.id == bill_id).first()
    if bill:
        bill.reminder_sent = True
        bill.reminder_sent_at = datetime.utcnow().isoformat()
        db.commit()
