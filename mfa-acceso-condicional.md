# MFA y acceso condicional

**Estado:** el MFA básico está activo en el tenant de pruebas. Las políticas de acceso condicional están diseñadas, pero no aplicadas: exigen una licencia Microsoft Entra ID P1 que este tenant no tiene.

## Lo que está activo

Los valores predeterminados de seguridad protegen a todos los usuarios con MFA mediante la aplicación Microsoft Authenticator. Son gratuitos, pero no permiten elegir a quién ni cuándo se aplica.

![Valores predeterminados de seguridad activos](evidencias/12-mfa-valores-seguridad.png)

Los métodos de autenticación habilitados incluyen Authenticator y claves de paso. SMS y llamada están deshabilitados.

![Métodos de autenticación](evidencias/13-metodos-autenticacion.png)

El portal confirma que falta la licencia para crear políticas propias.

![Acceso condicional sin licencia](evidencias/14-acceso-condicional-licencia.png)

## Políticas diseñadas

| Política | A quién | Condición | Control | Licencia |
| --- | --- | --- | --- | --- |
| Exigir MFA | Todos los usuarios | Cualquier aplicación | Pedir MFA | P1 |
| Bloquear autenticación heredada | Todos los usuarios | Clientes que no admiten MFA | Bloquear | P1 |
| Bloquear países no usados | Todos los usuarios | Ubicación fuera de Perú | Bloquear | P1 |
| Frenar entradas de riesgo | Todos los usuarios | Riesgo de inicio de sesión alto | Bloquear | P2 |

Todas excluyen las cuentas de emergencia, para no quedar fuera del tenant por un error de configuración.

## Cómo se aplicarían

1. Conseguir una licencia P1, P2 o de prueba.
2. Crear las cuentas de emergencia y excluirlas de cada política.
3. Crear cada política en modo **solo informe** y revisar su efecto al menos una semana.
4. Desactivar los valores predeterminados de seguridad y activar enseguida las políticas, para no dejar el tenant sin MFA.

## Preguntas de entrevista

- **¿Qué diferencia hay entre los valores predeterminados y el acceso condicional?** Los primeros aplican lo mismo a todos y son gratuitos. El segundo decide según usuario, aplicación, ubicación o riesgo, y necesita licencia.
- **¿Por qué empezar en modo solo informe?** Para ver a quién afectaría la política antes de bloquear a nadie.
- **¿Por qué bloquear la autenticación heredada?** Porque esos protocolos no admiten MFA y permiten entrar solo con la contraseña.
- **¿Qué es una cuenta de emergencia?** Una cuenta de administrador reservada para recuperar el acceso si una política deja fuera a todos.

## Referencias

- [Licencias y MFA en Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-mfa-licensing)
- [Planear el acceso condicional](https://learn.microsoft.com/en-us/entra/identity/conditional-access/plan-conditional-access)
