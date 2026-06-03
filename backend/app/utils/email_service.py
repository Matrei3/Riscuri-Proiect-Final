import asyncio
import aiosmtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from app.database import settings


async def send_reminder_email(to_email: str, owner_name: str, apartment_number: str,
                               total_amount: float, month: int, year: int, due_date):
    MONTHS_RO = {
        1: "Ianuarie", 2: "Februarie", 3: "Martie", 4: "Aprilie",
        5: "Mai", 6: "Iunie", 7: "Iulie", 8: "August",
        9: "Septembrie", 10: "Octombrie", 11: "Noiembrie", 12: "Decembrie",
    }
    month_name = MONTHS_RO.get(month, str(month))

    msg = MIMEMultipart("alternative")
    msg["Subject"] = f"Reminder plata intretinere {month_name} {year} - Apt. {apartment_number}"
    msg["From"] = settings.smtp_from
    msg["To"] = to_email

    body_html = f"""
    <html><body style="font-family: Arial, sans-serif; color: #333;">
    <h2 style="color: #c0392b;">Reminder plata intretinere</h2>
    <p>Stimate/a <strong>{owner_name}</strong>,</p>
    <p>Va aducem la cunostinta ca <strong>intretinerea aferenta lunii {month_name} {year}</strong>
    pentru <strong>apartamentul {apartment_number}</strong> nu a fost achitata.</p>
    <table style="border-collapse:collapse; margin: 16px 0;">
      <tr>
        <td style="padding: 8px 16px; background:#f5f5f5; border:1px solid #ddd;"><strong>Suma datorata</strong></td>
        <td style="padding: 8px 16px; border:1px solid #ddd; color:#c0392b;"><strong>{total_amount:.2f} RON</strong></td>
      </tr>
      <tr>
        <td style="padding: 8px 16px; background:#f5f5f5; border:1px solid #ddd;"><strong>Scadenta</strong></td>
        <td style="padding: 8px 16px; border:1px solid #ddd;">{due_date}</td>
      </tr>
    </table>
    <p>Va rugam sa efectuati plata cat mai curand posibil.</p>
    <p style="color:#888; font-size:12px;">Administratia blocului</p>
    </body></html>
    """

    msg.attach(MIMEText(body_html, "html"))

    try:
        await aiosmtplib.send(
            msg,
            hostname=settings.smtp_host,
            port=settings.smtp_port,
            username=settings.smtp_user,
            password=settings.smtp_password,
            start_tls=True,
        )
        return True
    except Exception as e:
        print(f"Email error pentru {to_email}: {e}")
        return False
