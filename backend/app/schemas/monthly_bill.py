from pydantic import BaseModel
from typing import Optional
from datetime import date


class MonthlyBillOut(BaseModel):
    id: int
    apartment_id: int
    month: int
    year: int
    water_consumption: float
    water_amount: float
    gas_amount: float
    common_amount: float
    total_amount: float
    paid: bool
    paid_date: Optional[date] = None
    due_date: Optional[date] = None
    reminder_sent: bool
    apartment_number: Optional[str] = None
    owner_name: Optional[str] = None

    class Config:
        from_attributes = True


class MonthlyBillUpdate(BaseModel):
    paid: Optional[bool] = None
    paid_date: Optional[date] = None


class BillGenerateRequest(BaseModel):
    month: int
    year: int
