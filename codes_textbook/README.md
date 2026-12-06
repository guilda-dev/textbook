# 教科書のプログラム（codes_textbook）の GUILDA v4 版

石崎孝幸 編著『電力系統のシステム制御工学 ―システム数理とMATLABシミュレーション―』（コロナ社, 2022）の
プログラム3-1〜3-38（例3.8〜3.19）を GUILDA v4 で書いたものです。

## 実行方法

リポジトリのルートフォルダで（GUILDA は `setup_guilda` がパスに加えます）、コマンド ウィンドウで `exe_codes_textbook` を実行し、例の番号を入力します（例: `3.18`）。
番号を引数で与えることもできます。

```matlab
exe_codes_textbook("3.18")
```

v4 版スクリプトはベースワークスペースで実行されるので、実行後に変数（`net`, `res`, `t`, `x`, `V`, `I` など）を確かめられます。

## v4 版を作らなかった例

例3.8〜3.10 と例3.14 には v4 版がありません。

- 例3.8（fsolve の使い方）と例3.14（RLC 回路の ODE と DAE）は電力系統の解析ではなく、MATLAB の `fsolve` と `ode45`・`ode15s` の使い方を示す例です。
  GUILDA で置き換える処理がありません。
- 例3.9・3.10 は潮流方程式を `fsolve` で解く手順を、関数を手で書いて示す例です。
  GUILDA で書くと例3.13 の v4 版と同じ `calculate_powerflow` の呼び出しになり、手順を示すという例の目的がなくなります。
  計算する潮流は例3.11・3.13 と同じです。

## ファイル対応表

|例|電力テキスト内のプログラム番号|v4 版ファイル|
|:----|:----|:----|
|例3.11|プログラム3-11|example3.11/main_ex4.m|
|例3.12|プログラム3-14|example3.12/main_admittance.m|
|例3.13|プログラム3-16|example3.13/main_power_flow.m|
|例3.15|プログラム3-22|example3.15/main_simulation_3bus_simple.m|
|例3.16|プログラム3-27|example3.16/main_simulation_3bus.m|
|例3.17|プログラム3-30|example3.17/main_simulation_3bus_equilibrium.m|
|例3.18|プログラム3-33|example3.18/main_simulation_3bus_fault.m|
|例3.19|プログラム3-38|example3.19/main_simulation_3bus_input.m|

## モデル

発電機 `gen-1axis` は dq 座標で書いた 1 軸モデルです（`Vq = |V| cos(δ - ∠V)`, `Vd = |V| sin(δ - ∠V)`）。

```
dδ/dt = 2π Hz ω
M dω/dt = -D ω - P + Pmech,        P = Vd Id + Vq Iq
Td' dEq/dt = -Eq - (Xd - Xd') Id + Vfield,   Id = (Eq - Vq)/Xd',  Iq = Vd/Xq
```

`Xq = Xd'`（非突極機）とすると、`Id`, `Iq` は `I = (E e^{jδ} - V)/(jXd')` の dq 成分に、
`Td' dEq/dt` の右辺は `-(Xd/Xd') Eq + (Xd/Xd' - 1) Vq + Vfield` になります。
状態の並びは `[delta; omega; Eq]`、電流の向きは機器から母線へ流れ込む向きが正です。

負荷 `load-impedance` は `I = -V/(R + jX)` です。入力は `R`, `X` そのもの（平衡点の値に加える値）です。
例3.19 では、負荷のインピーダンスを `R = R0(1+u1)`, `X = X0(1+u2)` と変えるため、入力に `R0·u1`, `X0·u2` を与えます。

母線の地絡（`add_fault`, 状態 `"BG"`）は、地絡中の母線の電圧を 0 に保ちます。
