from sqlalchemy import Column, Integer, String
from sqlalchemy.orm import relationship
from app.database import Base


class Apartment(Base):
    __tablename__ = "apartments"

    id = Column(Integer, primary_key=True, index=True)
    number = Column(String, unique=True, nullable=False, index=True)
    owner_name = Column(String, nullable=False)
    phone = Column(String, nullable=True)
    email = Column(String, nullable=True)
    persons_count = Column(Integer, default=1)

    water_indexes = relationship("WaterIndex", back_populates="apartment", cascade="all, delete-orphan")
    monthly_bills = relationship("MonthlyBill", back_populates="apartment", cascade="all, delete-orphan")
