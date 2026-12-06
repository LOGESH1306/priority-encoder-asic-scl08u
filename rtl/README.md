# RTL Source Files (`rtl/source/`)

| File | Module | Description |
|---|---|---|
| [`priority_encoder_core.v`](source/priority_encoder_core.v) | `priority_encoder_core` | Purely combinational 4-to-2 active-high priority encoder (`in[3] > in[2] > in[1] > in[0]`, outputs `out[1:0]` and `valid`). |
| [`priority_encoder_io.v`](source/priority_encoder_io.v) | `priority_encoder` | Top-level chip wrapper instantiating `priority_encoder_core`, `4× IPAD00` CMOS input pads, `3× (INVR02 → INVR05)` output pad driver chains (`(* keep = "true" *)`), and `3× OTPD02` 4 mA output pads. |
