# Gestiune Bloc - Aplicatie intretinere bloc

## Cerinte
- Python 3.10+
- Flutter SDK 3.x (pentru frontend web)

---

## Backend (FastAPI + SQLite)

### Instalare

```bash
cd backend
pip install -r requirements.txt
```

### Configurare
Copiaza `.env.example` in `.env` si completeaza datele SMTP:
```
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=emailul_tau@gmail.com
SMTP_PASSWORD=parola_aplicatie_google
SMTP_FROM=emailul_tau@gmail.com
```

### Pornire server
```bash
cd backend
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

API disponibil la: http://localhost:8000
Documentatie Swagger: http://localhost:8000/docs

### Credentiale implicite
- Utilizator: `admin`
- Parola: `admin123`

---

## Frontend (Flutter Web)

### Instalare Flutter
1. Descarca Flutter SDK de la https://flutter.dev
2. Adauga `flutter/bin` la PATH

### Instalare dependente si rulare
```bash
cd frontend
flutter pub get
flutter run -d chrome
```

Sau pentru build productie:
```bash
flutter build web
```
Fisierele se genereaza in `frontend/build/web/` si pot fi servite cu orice server web static.

---

## Arhitectura MVC

```
backend/
  app/
    models/      # M - modele SQLAlchemy (baza de date)
    controllers/ # C - logica de business
    views/       # V - rute REST API
    schemas/     # Scheme Pydantic (validare/serializare)
    utils/       # email, excel export, scheduler

frontend/
  lib/
    models/      # M - clase de date Dart
    controllers/ # C - stare si logica (Provider)
    views/       # V - interfata utilizator Flutter
    services/    # Comunicare HTTP cu backend-ul
    widgets/     # Componente UI reutilizabile
```

## Flux lunar

1. **Furnizori** - configureaza furnizorii cu sume fixe (lift, gunoi, femeie serviciu)
2. **Facturare > Indexuri Apa** - introdu indexul vechi si nou per apartament
3. **Facturare > Factura Gaz** - introdu suma totala factura gaz pe bloc
4. **Facturare > Genereaza** - sistemul calculeaza automat costurile per apartament
5. **Rapoarte** - marcheaza platile si exporta Excel
6. **Email automat** - zilnic la 09:00 se verifica facturile cu scadenta depasita si se trimit remindere

## Formula calcul

```
Apa per apt    = consum_individual (m3) x pret_m3
Gaz per apt    = factura_totala_gaz / nr_apartamente
Comune per apt = suma(furnizori_activi) / nr_apartamente
TOTAL          = Apa + Gaz + Comune
```
