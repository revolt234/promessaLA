# Promessa di Matrimonio — Lorenzo e Angela

Invito digitale realizzato in **Flutter Web** per la promessa di matrimonio di Lorenzo e Angela.

## Apri l'invito

**[https://revolt234.github.io/promessaLA/](https://revolt234.github.io/promessaLA/)**

## Dettagli evento

- **Data:** 2 giugno 2027 (orario in fase di definizione)
- **Luogo:** Tenuta Porta Ventura, Roccadaspide (SA)

## Funzionalità

- Apertura animata della busta con video introduttivo
- Conto alla rovescia in tempo reale
- Indicazioni stradali tramite Google Maps
- Salvataggio data su Google Calendar e Apple / iOS (`.ics`)
- Conferma presenza (RSVP) via WhatsApp o chiamata

## Sviluppo locale

```bash
flutter pub get
flutter run -d chrome
```

Per verificare il codice e generare la build web per GitHub Pages:

```bash
flutter analyze
flutter build web --release --base-href "/promessaLA/"
```

Il deploy su GitHub Pages avviene automaticamente a ogni push sul branch `main` tramite [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml).
