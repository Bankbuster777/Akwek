# RAACO CarryLite 55 5×10 공구 트레이

![미리보기](preview.png)

| 파일 (`stl/`) | 크기 (mm) | 용도 |
|---|---|---|
| small_left, small_right | 196.3 × 54.4 | 맨 앞줄: 작은 공구 (긴 칸 1, 작은 칸 4) |
| wrench_left | 196.3 × 109.1 | 13, 10, 10 mm 렌치 |
| wrench_right | 196.3 × 109.1 | 8 mm 렌치, 홈 바, 짧은 렌치, 소품 칸 |
| torque_left, torque_right | 196.3 × 109.1 | 토크렌치 2개, 소품 칸 |

## 출력
PLA, 바닥면 그대로, 서포트 없음, 0.2 mm, 벽 3줄, 채움 12% (small은 15%). 전체 약 1 kg.

## 먼저 `fit_test/`를 뽑아 확인
1. `1_outline`, `2_outline`: 렌치 윤곽. 사방 약 0.4 mm 여유가 정상
2. `3_torque_snap`: 긴 토크렌치의 크롬 튜브를 위에서 눌러 끼움
3. `4_case_floor`: 케이스 바닥 구석에 놓아 격자와 맞는지 확인

## 조절값 (`source/`)
`rib_w`, `rib_h` 바닥 돌기 / `fit` 토크렌치 여유 / `snap_reach` 튜브 스냅 / `squeeze` 렌치 스프링 압력

공구 치수는 사진에서 원근을 보정해 잰 값입니다. 케이스 바닥 돌기의 폭과 높이는 공개 자료가 없어 추정한 값(홈 폭 3 mm, 깊이 2 mm)입니다.
