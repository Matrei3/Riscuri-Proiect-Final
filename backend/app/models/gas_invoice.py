from sqlalchemy import Column, Integer, Float, UniqueConstraint
from app.database import Base


class GasInvoice(Base):
    __tablename__ = "gas_invoices"

    id = Column(Integer, primary_key=True, index=True)
    month = Column(Integer, nullable=False)
    year = Column(Integer, nullable=False)
    total_amount = Column(Float, nullable=False)

    __table_args__ = (
        UniqueConstraint("month", "year", name="uq_gas_month_year"),
    )
