# Flujo de trabajo con Git y GitHub

## Por cada tarjeta de Trello

```bash
git checkout main
git pull
git checkout -b feature/<componente>   # ej. feature/firestore-reportes
# ... programar ...
flutter analyze
flutter test
git add .
git commit -m "feat: ..."
git push -u origin feature/<componente>
```

Después: abrir el Pull Request en GitHub → revisar que la app compile → hacer
merge → pegar el enlace del PR en la tarjeta → mover la tarjeta a **Terminado**.

## Convención de commits

`feat:` nueva función · `fix:` corrección · `docs:` documentación ·
`refactor:` reorganizar código · `test:` pruebas

## Reglas

- Nunca subir claves, contraseñas ni el `api_secret` de Cloudinary.
- Una rama por tarjeta de Trello, con el enlace al PR en la tarjeta.
- Si algo se bloquea, mover la tarjeta a **Bloqueado** con una nota de la causa.
