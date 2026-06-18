# 干烧検知ロジック — 最終改善方案

> 確定版 2026/06/15  
> 赤色太線 = 変更・追加箇所

## 1. 変更方針サマリ

| # | 変更内容 | 優先度 | 影響範囲 |
| --- | --- | --- | --- |
| ① | `main.c` 履歴強制CLR削除 | P0（即日） | main.c 1行 |
| ② | HVMCU Flash STORE呼出し追加 | P0（即日） | HtrMonitor.c 3行 |
| ③ | abs_tw_flag条件拡張（温升速率パス追加） | P1（6月末） | HtrMonitor.c 新規判定 |
| ④ | LV ON/OFF累積カウンタ追加 | P1（6月末） | HtrMonitor.c 新規変数+ロジック |
| ⑤ | Recovery条件厳格化 | P1（6月末） | HtrMonitor.c 状態遷移条件変更 |
| ⑥ | 3回検知恒久故障判定 | P2 | DryHeatingHistory連携 |

## 2. 変更箇所を含む完全状態遷移図

以下のMermaid図で **赤色(stroke:red)** のノード/エッジが変更・追加箇所。

```mermaid
stateDiagram-v2
    [*] --> NORMAL

    NORMAL --> DURING_JUDGE_SLEEP_ERR : mid温度 > 100°C\n（従来通り）
    NORMAL --> DURING_JUDGE_SLEEP_ERR : 🔴 温升速率 > 閾値\nabs_tw_flag=SET
    NORMAL --> DURING_JUDGE_SLEEP_ERR : 🔴 LV OFF時リセットしない累積\nON/OFF ≥ 5回

    DURING_JUDGE_SLEEP_ERR --> DRY_HEATING_ERR : 条件継続
    DRY_HEATING_ERR --> NORMAL : Recovery条件成立
    DRY_HEATING_ERR --> PERMANENT_FAULT : 🔴 3回検知

    state PERMANENT_FAULT {
      [*] --> STORE
      STORE --> LOCKED
    }
```

## 3. データフロー変更図

```mermaid
flowchart TD
    subgraph OLD["従来のデータフロー"]
      T1[入口水温] --> DIFF[温度差計算]
      T2[出口水温] --> DIFF
      T3[❌ mid水温<br/>★廃止] -.->|不可靠| DIFF
      DIFF --> ABS[abs_tw_flag判定<br/>outlet_inlet_abs ≤ 3~4°C]
    end

    subgraph RATE_FLOW["🔴 追加データフロー［変更③］"]
      T1 --> TILT[温升速率計算<br/>5000ms窓]
      T2 --> TILT
      TILT --> RATE{{"🔴 rate_flag判定<br/>max(inlet_tilt, outlet_tilt) > 閾値<br/>OR<br/>|inlet_tilt - outlet_tilt| > 片側閾値"}}
    end

    subgraph ACCUM_FLOW["🔴 追加データフロー［変更④］"]
      T1 --> ACCUM["🔴 累積温升カウンタ<br/>LV OFF時リセットしない"]
      T2 --> ACCUM
      ACCUM --> ACCUM_J{{"🔴 累積判定<br/>累積 > 閾値<br/>OR ON/OFF ≥ 5回"}}
    end

    ABS --> OR_GATE{{"🔴 OR結合<br/>abs_tw_flag=SET<br/>OR rate_flag=SET<br/>OR accum_flag=SET"}}
    RATE --> OR_GATE
    ACCUM_J --> OR_GATE
    OR_GATE -->|SET| SM[状態機へ入力]

    style T3 fill:#ffcccc,stroke:#ff0000,stroke-width:3px
    style RATE fill:#fff0f0,stroke:#ff0000,stroke-width:3px
    style ACCUM fill:#fff0f0,stroke:#ff0000,stroke-width:3px
    style ACCUM_J fill:#fff0f0,stroke:#ff0000,stroke-width:3px
    style OR_GATE fill:#fff0f0,stroke:#ff0000,stroke-width:3px
```

## 4. 実装メモ

```c
if (abs_tw_flag || rate_flag || accum_flag) {
    dry_heating_candidate = true;
}
```

- `abs_tw_flag`: 既存判定を保持
- `rate_flag`: 温升速率による早期検知
- `accum_flag`: LV ON/OFF反復による累積検知
