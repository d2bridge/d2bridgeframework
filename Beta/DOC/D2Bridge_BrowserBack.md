# D2Bridge BrowserBack

Optional handling of the browser Back button in SPA navigation.

Default is off. Existing apps do not change until `BrowserBack` is enabled in the server console.

## Options

```pascal
D2BridgeServerController.Prism.Options.BrowserBack := True;
D2BridgeServerController.Prism.Options.BrowserBackStayOnHome := True;
```

| Property | Default | Meaning |
|---|---|---|
| `BrowserBack` | `False` | When `True`, Back is handled by D2Bridge. |
| `BrowserBackStayOnHome` | `True` | On the last level: `True` stays on Home; `False` calls `CloseSession`. |

Home is always `PrimaryForm`, not a fixed form name.

## Behaviour (trap pattern)

1. Each page load arms one extra history entry (`pushState` with `{ d2b: 1 }`).
2. Opening a form via menu only reloads the page. It does **not** run Back logic.
3. Browser Back hits the trap → server closes, in order: popup → secondary form (one step).
4. With `BrowserBackStayOnHome = True`, Back does **not** return to `PrimaryForm` when it is still under the stack (typical Login under Dashboard/Menu). It re-arms the trap and stays on the current home screen.
5. When only one form remains:
   - `BrowserBackStayOnHome = True` — re-arm trap and stay.
   - `BrowserBackStayOnHome = False` — `PrismSession.Close`.

On every `popstate`, the client re-arms the trap **synchronously** before talking to the server, so a fast double-Back cannot leave to Login. Spurious `popstate` without `state.d2b` only re-traps (no close).

## Local test

Enable both options in the server console. Rebuild so `prism.rc` / `prism.res` / `prism.lrs` pick up the core HTML.

With `LogHang=True`, a real Back shows:

`Form = ... | Component = BrowserBack | Event = BrowserBack`
