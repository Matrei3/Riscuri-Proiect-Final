from sqlalchemy import Column, Integer, String, Float, Boolean
from app.database import Base


class Supplier(Base):
    __tablename__ = "suppliers"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    service_type = Column(String, nullable=False)
    monthly_amount = Column(Float, nullable=False)
    active = Column(Boolean, default=True)
