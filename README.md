# claude-usage-bar

Status line para [Claude Code](https://claude.com/claude-code) que muestra el uso de tu suscripción sin salir de la terminal.

```
Sonnet 5.5 | ctx 6% | 5h ░░░░░░░░░░ 1% ↻ 2h 10m (22:07) | 7d ██░░░░░░░░ 15% ↻ 2d 22h (Tue 01 18:47) | $0.14
```

| Campo | Qué es |
|---|---|
| `ctx` | % de la ventana de contexto usada |
| `5h` | Uso de la ventana de 5 horas, tiempo hasta el reinicio y hora exacta |
| `7d` | Uso semanal, tiempo hasta el reinicio y fecha/hora exacta |
| `$` | Coste equivalente en API de la sesión (con suscripción no lo pagas) |

Barras en verde, amarillo desde 75% y rojo desde 90%.

## Instalación

Requiere `jq` y `bash`.

```bash
curl -fsSL https://raw.githubusercontent.com/byblinder/claude-usage-bar/main/install.sh | bash
```

O clonando:

```bash
git clone https://github.com/byblinder/claude-usage-bar && bash claude-usage-bar/install.sh
```

Copia el script a `~/.claude/claude-usage-bar.sh` y fija `statusLine` en `~/.claude/settings.json` (guarda backup en `settings.json.bak`). Reinicia Claude Code.

## Notas

- `5h` y `7d` solo aparecen con suscripción (Pro/Max) y tras la primera respuesta de la sesión. Con API key no hay límites que mostrar.
- Solo usa los datos que Claude Code pasa al status line (`rate_limits`). Créditos extra o reinicios excepcionales no están disponibles ahí.
- Funciona en macOS y Linux. En Windows, vía WSL o Git Bash.

## Licencia

MIT
