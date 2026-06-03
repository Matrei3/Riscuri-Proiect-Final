from pydantic import BaseModel
from typing import Optional


class GasInvoiceBase(BaseModel):
    month: int
    year: int
    total_amount: float


class GasInvoiceCreate(GasInvoiceBase):
    pass


class GasInvoiceUpdate(BaseModel):
    total_amount: Optional[float] = None


class GasInvoiceOut(GasInvoiceBase):
    id: int

    class Config:
        from_attributes = True
