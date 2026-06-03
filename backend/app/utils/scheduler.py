import asyncio
from apscheduler.schedulers.asyncio import AsyncIOScheduler
from sqlalchemy.orm import Session

from app.database import SessionLocal
from app.controllers.invoice_controller import get_overdue_unpaid_bills, mark_reminder_sent
from app.utils.email_service import send_reminder_email

scheduler = AsyncIOScheduler()


async def send_reminder_job():
    db: Session = SessionLocal()
    try:
        overdue = get_overdue_unpaid_bills(db)
        for item in overdue:
            bill = item["bill"]
            apt = item["apartment"]
            sent = await send_reminder_email(
                to_email=apt.email,
                owner_name=apt.owner_name,
                apartment_number=apt.number,
                total_amount=bill.total_amount,
                month=bill.month,
                year=bill.year,
                due_date=bill.due_date,
            )
            if sent:
                mark_reminder_sent(db, bill.id)
                print(f"Reminder trimis la {apt.email} (Apt. {apt.number})")
    finally:
        db.close()


def start_scheduler():
    scheduler.add_job(send_reminder_job, "cron", hour=9, minute=0, id="reminder_job", replace_existing=True)
    scheduler.start()


def stop_scheduler():
    if scheduler.running:
        scheduler.shutdown()
