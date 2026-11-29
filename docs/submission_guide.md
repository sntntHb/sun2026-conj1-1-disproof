# 提出手順書（Zenodo / arXiv）

このリポジトリは外部サービスへの登録・投稿を自動では行いません。以下は本人が手作業で行うための手順と文面です。

## 0. 提出前チェックリスト

- [ ] `python3 scripts/verify_disproof.py` が `ALL CHECKS PASSED` で終わる
- [ ] `cd lean && lake exe cache get && lake build` がエラーなしで終わる
- [ ] リポジトリ外の一時ファイルで `#print axioms SunConj.not_qlogconvex` を実行し、`propext, Classical.choice, Quot.sound` のみであることを確認
- [ ] GitHub Actions（CI）が緑になっている
- [ ] `paper/main.tex` の著者名・所属・連絡先を確認（現在は "Keito Takeyama, Faculty of Medicine, Hiroshima University"）
- [ ] 本文の謝辞に AI 支援の記載がある。各サービスの AI 利用ポリシーを確認する
- [ ] Sun 氏の論文の最新版（v5 以降）で予想の文言・番号が変わっていないか確認（https://arxiv.org/abs/2505.02767）
- [ ] 既に同じ反証が出ていないか、arXiv・Google Scholar で `"2505.02767" q-log-convex` などを検索

## 1. Zenodo（GitHub 連携で DOI を取得）

1. https://zenodo.org に GitHub アカウントでログインする
2. Account → GitHub で `sntntHb/sun2026-conj1-1-disproof` を ON にする
3. GitHub でリリース `v1.0.0` を作る（または作り直す）と、Zenodo が自動でアーカイブして DOI を発行する
4. Zenodo 側でメタデータを編集する:
   - Title: `The polynomials Σ C(n+k,k)^m q^k are not q-log-convex for m ≥ 4 (code, formal proof and paper)`
   - Upload type: Software（論文 PDF を別にするなら Publication / Preprint）
   - Authors: Takeyama, Keito（ORCID があれば追加）
   - Keywords: q-log-convexity; binomial coefficients; counterexample; Lean 4; Mathlib
   - License: MIT（コード）/ CC BY 4.0（論文）
   - Related identifiers: `arXiv:2505.02767` — "is supplement to" ではなく "references"
5. 発行された DOI バッジを README に追記する

### Zenodo 用の説明文（Description）

> We disprove the second part of Conjecture 1.1(i) of Z.-W. Sun (arXiv:2505.02767v4) for every m ≥ 4.
> For P_n^{(m)}(q) = Σ_{k=0}^{n} C(n+k,k)^m q^k, the q^2-coefficient of P_{n-1}P_{n+1} − P_n^2 is negative
> for (m,n) = (4,23), (5,7), (6,5) and for n = 4 when m ≥ 7, and tends to −∞ as n → ∞ for each fixed m ≥ 4.
> The archive contains an exact-integer Python verification, a complete Lean 4/Mathlib formal proof
> (no sorry; axioms: propext, Classical.choice, Quot.sound) and the paper. The cases m = 2, 3 remain open.

## 2. arXiv

1. arXiv アカウントを作る。初投稿の分野では **endorsement（推薦）** が必要になることがある（math.CO）。必要な場合は arXiv の案内に従って推薦者を探す
2. 分類: Primary `math.CO`、Cross-list `math.NT`（任意）
3. アップロード: `paper/main.tex` と（必要なら）図。`main.pdf` は不要（arXiv が TeX からビルドする）。ローカルで `latexmk -pdf main.tex` が警告以外なしで通ることを確認済み
4. Comments 欄の例: `4 pages. Lean 4 formalization and verification scripts: https://github.com/sntntHb/sun2026-conj1-1-disproof`
5. MSC: 05A20 (Combinatorial inequalities), 11B65 (Binomial coefficients)

### arXiv 用アブストラクト

> Z.-W. Sun conjectured that for every integer m ≥ 2 the polynomial sequence
> P_n^{(m)}(q) = \sum_{k=0}^{n} \binom{n+k}{k}^m q^k is q-log-convex. We show that this fails for every m ≥ 4:
> the coefficient of q^2 in P_{n-1}^{(m)}(q)P_{n+1}^{(m)}(q) - P_n^{(m)}(q)^2 is negative for n = 23 when m = 4,
> n = 7 when m = 5, n = 5 when m = 6 and n = 4 when m ≥ 7. For each fixed m ≥ 4 this coefficient tends to
> -\infty as n → ∞. The main theorem is formally verified in Lean 4 with Mathlib.

## 3. Sun 氏への連絡（任意・推奨）

予想の提唱者に、投稿前または投稿直後に短いメールで知らせるのが礼儀として一般的です。arXiv 論文に記載のアドレスを使い、反例 (m,n) = (4,23) と Lean 証明のリンクだけを簡潔に伝えます。

## 4. 注意点

- m = 2, 3 は未解決と明記する（「予想全体を反証」とは書かない）
- m = 5 の最小の反例は n = 7（n = 8 も負だが最小ではない）
- 漸近評価（Theorem 1.2）は紙の上の証明と Python の多項式計算（2 ≤ m ≤ 20）による確認のみで、Lean では形式化していない
