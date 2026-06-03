from sqlalchemy import Column, Integer, Float, String
from app.database import Base


class AppSettings(Base):
    __tablename__ = "app_settings"

    id = Column(Integer, primary_key=True, default=1)
    water_price_per_m3 = Column(Float, default=5.0)
    reminder_days = Column(Integer, default=30)
    due_day_of_month = Column(Integer, default=25)
