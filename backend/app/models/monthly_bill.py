from sqlalchemy import Column, Integer, Float, Boolean, String, ForeignKey, Date, UniqueConstraint
from sqlalchemy.orm import relationship
from app.database import Base


class MonthlyBill(Base):
    __tablename__ = "monthly_bills"

    id = Column(Integer, primary_key=True, index=True)
    apartment_id = Column(Integer, ForeignKey("apartments.id"), nullable=False)
    month = Column(Integer, nullable=False)
    year = Column(Integer, nullable=False)

    water_consumption = Column(Float, default=0.0)
    water_amount = Column(Float, default=0.0)
    gas_amount = Column(Float, default=0.0)
    common_amount = Column(Float, default=0.0)
    total_amount = Column(Float, default=0.0)

    paid = Column(Boolean, default=False)
    paid_date = Column(Date, nullable=True)
    due_date = Column(Date, nullable=True)

    reminder_sent = Column(Boolean, default=False)
    reminder_sent_at = Column(String, nullable=True)

    apartment = relationship("Apartment", back_populates="monthly_bills")

    __table_args__ = (
        UniqueConstraint("apartment_id", "month", "year", name="uq_bill_apt_month_year"),
    )
