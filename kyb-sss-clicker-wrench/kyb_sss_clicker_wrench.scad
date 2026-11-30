// ============================================================================
//  KYB SSS 압축(컴프레션) 클리커 로우프로파일 렌치 – Stark Varg MX 용
//  Low-profile compression-clicker wrench for KYB SSS 48 mm forks
//
//  ▶ 출력 방향 : 모델은 이미 "출력 자세"로 놓여 있음
//      - 손잡이 휠의 윗면(사용 시 위를 보는 면)이 베드(Z=0)에 붙음
//      - 센터링 보스와 일자 블레이드가 위(+Z)를 향함 → 서포트 0
//  ▶ 모든 치수는 mm. 실측 후 아래 [사용자 실측값] 만 고치면 됨.
// ============================================================================

/* [사용자 실측값 – 반드시 캘리퍼로 확인] */
// 컴프레션 어저스터 일자 홈 폭 (블레이드 두께는 이 값 - clearance)
slot_width      = 1.6;
// 일자 홈 길이 (블레이드 길이는 이 값 - 0.6)
slot_length     = 9.0;
// 일자 홈 깊이 (블레이드 높이는 이 값 - 0.2)
slot_depth      = 2.0;
// 캡 윗면에서 어저스터 윗면까지 단차 (어저스터가 파여 있으면 +)
adjuster_recess = 1.0;

// 센터링 방식: "round"=캡 내부 원형 포켓, "octagon"=8각 포켓, "skirt"=캡 바깥 육각을 덮음, "none"
centering       = "round"; // [round, octagon, skirt, none]
// round/octagon: 캡 포켓 지름(원) 또는 맞변거리(8각)
pocket_size     = 24.0;
// round/octagon: 포켓 깊이
pocket_depth    = 3.0;
// skirt: 캡 바깥 육각 맞변거리 (렌치 사이즈)
cap_hex_af      = 50.0;
// skirt: 스커트 높이 (탑클램프와 간섭 안 나게 낮게)
skirt_height    = 3.0;

// 에어블리드 스크루 중심까지 거리 (보스가 이 영역을 피해야 함, 0=무시)
bleed_screw_r   = 0;
// 에어블리드 스크루 머리 지름
bleed_screw_d   = 7.0;

/* [핸들 휠] */
wheel_d         = 70;    // 휠 외경
wheel_t         = 5.0;   // 휠 두께 (핸들바 간섭 고려 4~6)
lobes           = 10;    // 손가락 걸림 돌기 수
scallop_d       = 13;    // 돌기 사이 파인 홈 지름
window_count    = 10;    // 경량화/그립 창 개수 (0=없음)

/* [출력 공차] */
clearance       = 0.25;  // 끼워맞춤 공차 (FDM 0.2~0.3)
edge_chamfer    = 0.6;   // 베드면 모서리 챔퍼 (엘리펀트풋 보정)

/* [표시] */
show_markings   = true;  // 베드면(사용 시 윗면)에 H/S 방향 표시

$fn = 96;
eps = 0.01;

// ---------------------------------------------------------------- 파생값
blade_t   = slot_width  - clearance;
blade_l   = slot_length - 0.6;
blade_h   = slot_depth  - 0.2 + adjuster_recess;
boss_h    = (centering == "round" || centering == "octagon") ? pocket_depth - 0.3 : 0;
boss_size = pocket_size - 2*clearance;

// ---------------------------------------------------------------- 형상
module wheel_profile() {
    difference() {
        circle(d = wheel_d);
        // 손가락 스캘럽
        for (i = [0:lobes-1]) rotate(i*360/lobes + 180/lobes)
            translate([wheel_d/2 + scallop_d*0.18, 0]) circle(d = scallop_d);
        // 그립 창 (돌기 안쪽 슬롯)
        if (window_count > 0 && centering != "skirt")   // 스커트 모드는 창이 스커트 밑에 걸려 브릿지 발생 → 생략
            for (i = [0:window_count-1]) rotate(i*360/window_count)
                hull() {
                    translate([wheel_d/2 - 9.5, -2.2]) circle(r = 1.6, $fn = 24);
                    translate([wheel_d/2 - 9.5,  2.2]) circle(r = 1.6, $fn = 24);
                    translate([wheel_d/2 - 5.5, -3.0]) circle(r = 1.6, $fn = 24);
                    translate([wheel_d/2 - 5.5,  3.0]) circle(r = 1.6, $fn = 24);
                }
    }
}

module wheel() {
    // 베드면 챔퍼 + 상면 둥근 느낌의 챔퍼
    hull_free_chamfer(wheel_t, edge_chamfer) wheel_profile();
}

// 2D 프로파일을 베드면/윗면 모서리 계단식 챔퍼(4단)와 함께 돌출
module hull_free_chamfer(h, c, n = 4) {
    union() {
        translate([0,0,c - eps]) linear_extrude(h - 2*c + 2*eps) children();
        for (k = [0:n-1]) {
            ins = c * (n - k) / n;          // 바깥에서 안으로 들어간 양
            translate([0,0,c*k/n])          linear_extrude(c/n + eps) offset(delta = -ins) children();
            translate([0,0,h - c*(k+1)/n])  linear_extrude(c/n + eps) offset(delta = -ins) children();
        }
    }
}

module boss() {
    if (centering == "round")
        cylinder(d = boss_size, h = boss_h);
    else if (centering == "octagon")
        rotate(22.5) cylinder(d = boss_size / cos(22.5), h = boss_h, $fn = 8);
}

module skirt() {
    if (centering == "skirt") {
        id = (cap_hex_af + 2*clearance) / cos(30);   // 육각 꼭짓점 지름
        difference() {
            cylinder(d = id + 6, h = skirt_height + eps);
            translate([0,0,-eps]) cylinder(d = id, h = skirt_height + 3*eps, $fn = 6);
        }
    }
}

// 블레이드: 뿌리 R필렛 + 끝단 챔퍼 (단면 프로파일을 길이방향 돌출)
module blade() {
    root = 0.8;   // 뿌리 보강 폭(한쪽)
    rotate([90,0,0]) linear_extrude(blade_l, center = true)
        polygon([
            [-blade_t/2 - root, 0],
            [-blade_t/2, root*1.2],
            [-blade_t/2, blade_h - 0.35],
            [-blade_t/2 + 0.3, blade_h],
            [ blade_t/2 - 0.3, blade_h],
            [ blade_t/2, blade_h - 0.35],
            [ blade_t/2, root*1.2],
            [ blade_t/2 + root, 0]
        ]);
}

module bleed_clear() {
    if (bleed_screw_r > 0)
        translate([bleed_screw_r, 0, wheel_t - eps])
            cylinder(d = bleed_screw_d + 2, h = 20);
}

// 베드면(=사용 시 윗면)에 음각 표시 – 베드에서 보면 거울상이므로 mirror
module markings() {
    d = 0.6;
    // 블레이드 방향 인덱스 화살표 (클릭 카운트용)
    for (s = [1, -1]) translate([0, s*(wheel_d/2 - 15), -eps])
        linear_extrude(d) rotate(s > 0 ? 0 : 180)
            polygon([[-2.5,-2],[2.5,-2],[0,2.5]]);
    // 위에서 봤을 때 시계방향 = H(하드), 반시계 = S(소프트)
    mirror([1,0,0]) translate([0,0,-eps]) linear_extrude(d) {
        translate([ 13, 0]) text("H", size = 6, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        translate([-13, 0]) text("S", size = 6, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        // 곡선 화살표 (H 방향: 시계)
        arc_arrow(r = 21, a0 = 15,  a1 = -30, cw = true);    // H 쪽: 시계방향
        arc_arrow(r = 21, a0 = 165, a1 = 210, cw = false);   // S 쪽: 반시계방향
    }
}
// a0 → a1 방향으로 그리는 원호 화살표 (화살촉은 a1)
module arc_arrow(r, a0, a1, cw, w = 1.4) {
    lo = min(a0, a1); hi = max(a0, a1);
    for (a = [lo:3:hi-3]) hull() {
        rotate(a)   translate([r,0]) circle(d = w, $fn = 12);
        rotate(a+3) translate([r,0]) circle(d = w, $fn = 12);
    }
    rotate(a1) translate([r,0]) rotate(cw ? -90 : 90)
        polygon([[-2.2,0],[2.2,0],[0,3.2]]);
}

// ---------------------------------------------------------------- 조립
difference() {
    union() {
        wheel();
        translate([0,0,wheel_t - eps]) boss();
        translate([0,0,wheel_t - eps]) skirt();
        translate([0,0,wheel_t + boss_h - 2*eps]) blade();
    }
    bleed_clear();
    if (show_markings) markings();
}
