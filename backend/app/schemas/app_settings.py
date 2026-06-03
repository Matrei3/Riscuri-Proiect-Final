from pydantic import BaseModel
from typing import Optional


class AppSettingsOut(BaseModel):
    id: int
    water_price_per_m3: float
    reminder_days: int
    due_day_of_month: int

    class Config:
        from_attributes = True


class AppSettingsUpdate(BaseModel):
    water_price_per_m3: Optional[float] = None
    reminder_days: Optional[int] = None
    due_day_of_month: Optional[int] = None
