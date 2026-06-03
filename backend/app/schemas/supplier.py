from pydantic import BaseModel
from typing import Optional


class SupplierBase(BaseModel):
    name: str
    service_type: str
    monthly_amount: float
    active: bool = True


class SupplierCreate(SupplierBase):
    pass


class SupplierUpdate(BaseModel):
    name: Optional[str] = None
    service_type: Optional[str] = None
    monthly_amount: Optional[float] = None
    active: Optional[bool] = None


class SupplierOut(SupplierBase):
    id: int

    class Config:
        from_attributes = True
