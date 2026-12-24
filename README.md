# Laboratorio IAM: altas, cambios y bajas en Microsoft Entra ID

Laboratorio personal del ciclo de vida de identidades (Joiner, Mover, Leaver) en un tenant de pruebas. Todos los usuarios son inventados.

![Finanzas después del cambio de Ana](evidencias/06-finanzas-despues.png)

## Qué contiene

| Parte | Qué es | Estado |
| --- | --- | --- |
| Primera práctica (22/12/2026) | Alta de María y Carlos, grupo de Créditos y baja de María, hechas a mano en el portal | Ejecutada; visible en la [auditoría](evidencias/README.md#auditoría) |
| Ciclo completo (24/12/2026) | Alta de Ana, Luis y Rosa, cambio de área de Ana y baja de Luis, en el portal | Ejecutado, con [capturas](evidencias/README.md) |
| Automatización | Script de PowerShell que hace el mismo ciclo desde un CSV tipo RR. HH. | Probado con un Entra ID simulado; falta ejecutarlo en un tenant real |
| [MFA y acceso condicional](mfa-acceso-condicional.md) | MFA básico y diseño de cuatro políticas | MFA activo, con capturas; políticas sin aplicar por falta de licencia |

El script, el ciclo del 24/12 y el diseño de políticas se hicieron con asistencia de IA (Claude).

## Qué demuestra

| Momento | Caso | Qué se hace | Principio |
| --- | --- | --- | --- |
| Alta | Ana, Luis y Rosa ingresan | Crea la cuenta, da clave temporal y asigna el grupo de su área | Acceso basado en roles (RBAC) |
| Cambio | Ana pasa de Créditos a Finanzas | Quita el grupo anterior y asigna el nuevo | Mínimo privilegio |
| Baja | Luis deja la empresa | Bloquea la cuenta, revoca sesiones y quita grupos | Revocación oportuna |

El script anota cada acción en `registro-auditoria.csv` con fecha, usuario y resultado. Las claves nunca se guardan ahí.

## Cómo ejecutar el script

Necesitas Windows, macOS o Linux con PowerShell 7 y la cuenta administradora de un tenant de pruebas. El script usa otros usuarios inventados (Pedro, Julia y Marco) para no chocar con los del portal.

1. Descarga el repositorio y abre PowerShell 7 en su carpeta.
2. Ejecuta:

   ```powershell
   ./ejecutar.ps1
   ```

3. Pega el tenant ID cuando lo pida. Está en la página de información general de Entra ID.
4. Inicia sesión y revisa los permisos antes de aceptarlos: el script pide administrar usuarios, grupos y sesiones.

El script se detiene en cada etapa para que revises el portal y tomes la captura:

| Etapa | Qué comprobar |
| --- | --- |
| Simulación | No cambia nada; solo muestra lo que haría |
| Altas | Existen Pedro, Julia y Marco, cada uno en su grupo |
| Cambio | Pedro está en `GRP-Finanzas` y ya no en `Grpcreditos` |
| Baja | La cuenta de Julia está deshabilitada y sin grupos |

Si Windows bloquea el script por venir de internet, ejecuta `Unblock-File ./*.ps1` y vuelve a intentarlo. Las claves temporales aparecen en pantalla: tápalas en las capturas.

## Preguntas de entrevista que responde

- **¿Por qué no borrar la cuenta de inmediato?** Porque puede hacer falta para una auditoría o para recuperar información. Primero se bloquea y luego se elimina según la política.
- **¿Por qué revocar sesiones si ya se bloqueó la cuenta?** Porque la persona podría tener sesiones abiertas. Revocar invalida sus tokens de renovación.
- **¿Por qué dar permisos por grupo?** Porque así el acceso depende del puesto, y revisarlo o quitarlo es más simple.
- **¿Cuál es el riesgo en un cambio de puesto?** Que la persona conserve permisos antiguos. Por eso se quita primero el grupo anterior.

## Referencia

- [Revocar el acceso de un usuario en Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/identity/users/users-revoke-access)
