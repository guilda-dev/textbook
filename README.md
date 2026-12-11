# 教科書のプログラム

石崎孝幸 編著『電力系統のシステム制御工学 ―システム数理とMATLABシミュレーション―』（コロナ社, 2022）
のサンプルコードと、教科書のグラフを描くプログラムです。

**目次は MATLAB で `README.mlx` を開いて見てください。** `README.mlx` は例ごとの目次で、ファイル名をクリックすると
そのファイルがエディターで開きます（MATLAB の現在のフォルダがどこでも開けます）。
このページ（GitHub）からはファイルを開けないので、ファイルの一覧だけを載せます。

## フォルダの内容

- `README.mlx`: 目次（MATLAB で開きます）
- `figures_textbook/`: 教科書のグラフを描くライブスクリプト（`example_X_Y.mlx`）と、共通の関数。GUILDA を使います。
- `codes_textbook/`: 教科書に載っているプログラム（プログラム3-1〜3-38、例 3.8〜3.19）を、載っているとおりに収めたもの。GUILDA は使いません。
- `setup_guilda.m`: GUILDA と `figures_textbook` を MATLAB のパスに加えます。MATLAB のセッションごとに 1 回実行します。

## 必要なもの

- MATLAB R2025a 以降と Optimization Toolbox（`fsolve`）。例 4.3、4.4 の図には Control System Toolbox も使います。
- GUILDA（`figures_textbook` だけに必要です）。次のどちらかで用意します。
  - サブモジュール `guilda/`: クローンした後、このフォルダで次を実行します。

    ```bash
    git submodule update --init --depth 1
    ```

  - 手元の GUILDA: MATLAB で環境変数 `GUILDA_ROOT` にそのフォルダを指定します（`setenv("GUILDA_ROOT", "/path/to/guilda")`）。

## はじめに: `setup_guilda` を 1 回実行する

MATLAB を起動したら、`figures_textbook` や `codes_textbook` のスクリプトを実行する前に、`setup_guilda` を 1 回実行してください。
MATLAB のセッションごとに 1 回で十分です。このフォルダ（リポジトリのルート）を現在のフォルダにして実行します
（`README.mlx` の「setup_guilda を実行する」のリンクなら、現在のフォルダはどこでもかまいません）。

```matlab
setup_guilda
```

`setup_guilda` は `GUILDA_ROOT`、サブモジュール `guilda/` の順に GUILDA を探してパスに加え、`figures_textbook` もパスに加えます。
GUILDA が見つからなければ、用意の仕方を表示して止まります。

## `figures_textbook`（教科書の図）

ライブスクリプトを開いて実行すると、図を描きます。

| ファイル | 対応箇所 | 図番号 | `flow` | `comp2` | `lossless` | 制御器 |
|:---|:---:|:---|:---:|:---|:---|:---|
| `example_2_3.mlx` | 例 2.3 | 図 2.10〜2.12 | 0 | `Gen_1axis` | `{}` | なし |
| `example_3_3.mlx` | 例 3.3 | 図 3.2 | 1, 2 | `L_impedance` | `"br23"` | なし |
| `example_3_4.mlx` | 例 3.4 | 図 3.3、図 3.4 | 1, 2 | `L_impedance` | `"br23"` | なし |
| `example_3_5.mlx` | 例 3.5 | 図 3.5、図 3.6 | 1, 2 | `L_impedance` | `"br23"` | なし |
| `example_4_2.mlx` | 例 4.2 | 図 4.2 | 0 | `Gen_1axis` | `{}` | なし |
| `example_4_3.mlx` | 例 4.3 | 図 4.5（蓄積関数） | 0 | `Gen_1axis` | `["br12", "br23"]`、`{}` | なし |
| `example_4_4.mlx` | 例 4.4 | 図 4.9（固有値の軌跡） | 0 | `Gen_1axis` | `["br12", "br23"]`、`{}` | なし |
| `example_4_5.mlx` | 例 4.5 | 図 4.10（低次元近似） | 0 | `Gen_1axis` | `{}` | なし |
| `example_4_6.mlx` | 例 4.6 | 図 4.11（安定性の分類） | 0 | `Gen_1axis` | `{}`（R、X を書き換え） | なし |
| `example_5_1.mlx` | 例 5.1 | 図 5.2 | 2 | `L_power` | `"br23"` | なし、AGC（`agc-PI`） |
| `example_5_2.mlx` | 例 5.2 | 図 5.3 | 2 | `L_power` | `"br23"` | AGC（`agc-PI`） |
| `example_5_3.mlx` | 例 5.3 | 図 5.5 | 2（表 5.2 の 2 つの設定） | `L_power` | `["br12", "br23"]` | AGC（`agc-PI`） |
| `example_5_5.mlx` | 例 5.5 | 図 5.12 | 1（例 5.4 の運転点に設定し直します） | `L_impedance` | `"br23"` | AVR（`avr-ST1`）、PSS（`pss-PSS1`） |

各例の計算の条件（運転点、入力の与え方、例 5.5 の平衡点など）は、ライブスクリプトの説明に書いてあります。

### 共通の関数

- `network_example3bus.m`: 教科書の 3 母線系統（例 2.1）を作り、潮流計算と平衡点の計算まで済ませて返します。

  ```matlab
  net = network_example3bus(flow=Value, comp2=Value, lossless=Value)
  ```

  - `flow`: 潮流設定（既定 1）。0 = 表 2.2 の定常値（δ\*、E\*）に対応する潮流設定、1 = 表 3.1、2 = 表 3.2。
  - `comp2`: 母線 2 に付加する機器（既定 `"L_impedance"`）。`"L_impedance"` = 定インピーダンス負荷（`load-impedance`）、
    `"L_power"` = 定電力負荷（`load-power`）、`"Gen_1axis"` = 同期発電機の一軸モデル（`gen-1axis`）。
  - `lossless`: 損失をなくす送電線（既定 なし）。`"br12"` = 母線 1-2 間、`"br23"` = 母線 2-3 間。

  `flow=0` は、表 2.2 の発電機の定常値 δ\*、E\* から母線電圧を計算し、母線 1 を slack 母線（その |V|・偏角）、
  母線 2・3 を PV 母線（その P・|V|）にした潮流設定です。平衡点は表 2.2 の δ\*、E\* に一致します
  （表 2.2 は母線 2 が発電機の場合の値です）。

- `linear_model_example3bus.m`: 発電機 3 台の 3 母線系統を、教科書の点（δ、E を数値で与えます）で
  `net.get_sys(点, Type="ODE", Form="absorbed")` にかけ、その状態行列から 4 章の行列を取り出します（例 4.2、4.3、4.4、4.5、4.6）。

  | 教科書の行列 | GUILDA の線形化（状態を [δ; Δω; E] の順に並べた `res.A` = Ψ） |
  |:---|:---|
  | Ψ | `res.A`（母線電圧を消去した ODE、時定数を掛けた形） |
  | L | `-M * Ψ(Δω, δ)` |
  | C_E | `-M * Ψ(Δω, E)` |
  | B_E | `T * Ψ(E, δ)` |
  | A_E | `T * Ψ(E, E)` |

  母線電圧 V は、与えた δ、E で代数方程式（送電網と発電機の `I = (E e^{jδ} - V)/(j Xd')`）を満たす値にします。
  教科書の式は Xq = Xd' の一軸モデルの場合で、`network_example3bus` の発電機もそうなっています。

## `codes_textbook`（教科書のプログラム）

教科書に載っているプログラムを、載っているとおりに収めたものです。各例のフォルダの `main_*.m` を実行します。
スクリプトは同じフォルダの関数を使うため、その例のフォルダを現在のフォルダにして実行してください（エディターの実行ボタンは、フォルダの変更を提案します）。

| フォルダ | ファイル | プログラム番号 |
|:---|:---|:---|
| `example3.8` | `func_ex1.m`、`main_ex1.m` | プログラム3-1、3-2 |
| `example3.9` | `func_ex2.m`、`main_ex2.m` | プログラム3-3、3-4 |
| `example3.10` | `func_ex3.m`、`main_ex3.m` | プログラム3-5、3-6 |
| `example3.11` | `bus_slack.m`、`bus_generator.m`、`bus_load.m`、`func_power_flow.m`、`main_ex4.m` | プログラム3-7〜3-11 |
| `example3.12` | `branch.m`、`get_admittance_matrix.m`、`main_admittance_matrix.m` | プログラム3-12〜3-14 |
| `example3.13` | `calculate_power_flow.m`、`main_power_flow.m` | プログラム3-15、3-16 |
| `example3.14` | `func_RLC_ode.m`、`main_RLC_ode.m`、`func_RLC_dae.m`、`main_RLC_dae.m` | プログラム3-17〜3-20 |
| `example3.15` | `func_simulation_3bus.m`、`main_simulation_simple.m` | プログラム3-21、3-22 |
| `example3.16` | `generator.m`、`load_impedance.m`、`func_simulation.m`、`simulate_power_system.m`、`main_simulation_3bus.m` | プログラム3-23〜3-27 |
| `example3.17` | `generator.m`、`load_impedance.m`、`main_simulation_3bus_equilibrium.m` | プログラム3-28〜3-30 |
| `example3.18` | `func_simulation.m`、`simulate_power_system.m`、`main_simulation_3bus_fault.m` | プログラム3-31〜3-33 |
| `example3.19` | `generator.m`、`load_impedance.m`、`func_simulation.m`、`simulate_power_system.m`、`main_simulation_3bus_input.m` | プログラム3-34〜3-38 |

各フォルダには、ほかに、前の例で作った関数（`branch.m`、`bus_slack.m` など）も入っています。
