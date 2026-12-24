# Laboratorio IAM: altas, cambios y bajas en Microsoft Entra ID

Laboratorio personal del ciclo de vida de identidades (Joiner, Mover, Leaver) en un tenant de pruebas. Todos los usuarios son inventados.

![Finanzas después del cambio de Ana](evidencias/06-finanzas-despues.png)

## Qué contiene

| Parte | Qué es | Estado |
| --- | --- | --- |
| Primera práctica (22/12/2026) | Alta de María y Carlos, grupo de Créditos y baja de María, hechas a mano en el portal | Ejecutada; visible en la [auditoría](evidencias/README.md#auditoría) |
| Ciclo completo (24/12/2026) | Alta de Ana, Luis y Rosa, cambio de área de Ana y baja de Luis, en el portal | Ejecutado, con [capturas](evidencias/README.md) |
| Automatización | Script de PowerShell que hace el mismo ciclo desde un CSV tipo RR. HH. | Probado con un Entra ID simulado; falta ejecutarlo en un tenant real |

El script y el ciclo del 24/12 se hicieron con asistencia de IA (Claude).

## Qué demuestra

| Momento | Caso | Qué se hace | Principio |
| --- | --- | --- | --- |
| Alta | Ana, Luis y Rosa ingresan | Crea la cuenta, da clave temporal y asigna el grupo de su área | Acceso basado en roles (RBAC) |
| Cambio | Ana pasa de Créditos a Finanzas | Quita el grupo anterior y asigna el nuevo | Mínimo privilegio |
| Baja | Luis deja la empresa | Bloquea la cuenta, revoca sesiones y quita grupos | Revocación oportuna |

El script anota cada acción en `registro-auditoria.csv` con fecha, usuario y resultado. Las claves nunca se guardan ahí.

## Cómo ejecutar el script

Usa un tenant donde Ana, Luis y Rosa no existan todavía: si ya existen, el script rechaza el alta.

### 1. Preparar

Abre PowerShell 7 en la carpeta del laboratorio e instala los módulos (solo la primera vez):

```powershell
Install-Module Microsoft.Graph.Users, Microsoft.Graph.Users.Actions, Microsoft.Graph.Groups, Microsoft.Graph.Identity.DirectoryManagement -Scope CurrentUser
```

### 2. Conectarte

Copia el id. de inquilino (tenant ID) desde la página de información general de Entra ID y pégalo cuando el comando lo pida:

```powershell
$tenant = Read-Host 'Tenant ID'
Connect-MgGraph -TenantId $tenant -Scopes 'User.ReadWrite.All','User.RevokeSessions.All','Group.ReadWrite.All','Domain.Read.All'
```

Acepta los permisos con la cuenta administradora de tu tenant de pruebas.

### 3. Altas

```powershell
./laboratorio-jml.ps1 -Csv ./1-altas.csv            # simula, no cambia nada
./laboratorio-jml.ps1 -Csv ./1-altas.csv -Aplicar   # ejecuta
```

Comprueba en el portal que existen los tres usuarios y que cada uno está en su grupo. Espera un par de minutos antes de seguir, porque Entra ID tarda en propagar los cambios.

### 4. Cambio de puesto

```powershell
./laboratorio-jml.ps1 -Csv ./2-cambios.csv -Aplicar
```

Comprueba que Ana está en `GRP-Finanzas` y ya no en `Grpcreditos`.

### 5. Baja

```powershell
./laboratorio-jml.ps1 -Csv ./3-bajas.csv -Aplicar
```

Comprueba que la cuenta de Luis está deshabilitada y sin grupos. Intenta iniciar sesión con ella: debe rechazarte.

### 6. Cerrar

```powershell
Disconnect-MgGraph
```

## Preguntas de entrevista que responde

- **¿Por qué no borrar la cuenta de inmediato?** Porque puede hacer falta para una auditoría o para recuperar información. Primero se bloquea y luego se elimina según la política.
- **¿Por qué revocar sesiones si ya se bloqueó la cuenta?** Porque la persona podría tener sesiones abiertas. Revocar invalida sus tokens de renovación.
- **¿Por qué dar permisos por grupo?** Porque así el acceso depende del puesto, y revisarlo o quitarlo es más simple.
- **¿Cuál es el riesgo en un cambio de puesto?** Que la persona conserve permisos antiguos. Por eso se quita primero el grupo anterior.

## Referencia

- [Revocar el acceso de un usuario en Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/identity/users/users-revoke-access)
