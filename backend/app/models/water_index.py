from sqlalchemy import Column, Integer, Float, ForeignKey, UniqueConstraint
from sqlalchemy.orm import relationship
from app.database import Base


class WaterIndex(Base):
    __tablename__ = "water_indexes"

    id = Column(Integer, primary_key=True, index=True)
    apartment_id = Column(Integer, ForeignKey("apartments.id"), nullable=False)
    month = Column(Integer, nullable=False)
    year = Column(Integer, nullable=False)
    previous_index = Column(Float, default=0.0)
    current_index = Column(Float, nullable=False)

    apartment = relationship("Apartment", back_populates="water_indexes")

    __table_args__ = (
        UniqueConstraint("apartment_id", "month", "year", name="uq_water_apt_month_year"),
    )

    @property
    def consumption(self):
        return max(0.0, self.current_index - self.previous_index)
