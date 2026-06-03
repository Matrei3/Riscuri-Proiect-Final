from pydantic import BaseModel
from typing import Optional


class WaterIndexBase(BaseModel):
    apartment_id: int
    month: int
    year: int
    previous_index: float = 0.0
    current_index: float


class WaterIndexCreate(WaterIndexBase):
    pass


class WaterIndexUpdate(BaseModel):
    previous_index: Optional[float] = None
    current_index: Optional[float] = None


class WaterIndexOut(WaterIndexBase):
    id: int
    consumption: float

    class Config:
        from_attributes = True
