// =============================================================
//  미니 구리스건 나사식 푸쉬툴 (Grease gun screw push tool)
//  부품: 1) housing  - 구리스건 몸통 끝에 끼우고 볼트로 조이는 하우징(암나사)
//        2) screw    - 손잡이 일체형 수나사
//        3) pusher   - 밀대(금속 컵) 안에 꼭 맞게 들어가는 누름판
//  part 변수를 바꿔서 하나씩 STL로 내보내세요.
// =============================================================

part = "all";   // "housing" | "screw" | "pusher" | "all"(조립 미리보기) | "plate"(출력 배치)

/* ---------- 실측값 (mm) ---------- */
cup_od      = 34.7;   // 밀대(금속 컵) 외경
cup_id      = 32.6;   // 밀대 내경
cup_h       = 11.5;   // 밀대 두께(높이)
lip_id      = 32.4;   // 구리스건 몸통 입구(말린 테두리) 내경
barrel_od   = 36.5;   // ★ 구리스건 몸통 외경 - 캘리퍼로 꼭 재서 수정하세요
                      //   (클램프로 약 ±1mm까지는 흡수됨)

/* ---------- 누름판(pusher) ---------- */
pusher_d    = 32.0;   // 입구 32.4 통과 + 컵 내경 32.6에 꼭 맞음
pusher_h    = 10.0;   // 컵 안쪽 깊이(약 10.7)보다 살짝 낮게
pin_d       = 8.0;    // 나사 끝 핀 지름
pin_len     = 8.0;
pin_fit     = 0.25;   // 핀 구멍 여유 (헐거우면 줄이기)

/* ---------- 나사 ---------- */
thr_d       = 20;     // 수나사 외경
thr_p       = 4;      // 피치 (한 바퀴에 4mm 전진)
thr_h       = 1.6;    // 나사산 높이
thr_clr     = 0.35;   // 암나사 반경 여유 (빡빡하면 0.45로)
travel      = 80;     // 밀대 이동 거리(스트로크)

/* ---------- 하우징 ---------- */
wall        = 3.2;    // 슬리브 두께
sleeve_len  = 30;     // 몸통에 씌워지는 길이
sleeve_clr  = 0.5;    // 몸통 외경 대비 지름 여유
end_wall    = 6;      // 끝판 두께
boss_d      = 32;     // 암나사 보스 외경
boss_len    = 22;     // 보스 길이 (end_wall+boss_len = 나사 물림 길이)
slot_w      = 3;      // 클램프 슬릿 폭
bolt_d      = 4.4;    // M4 볼트 구멍
nut_af      = 7.3;    // M4 너트 대변(여유 포함)
nut_t       = 3.4;

/* ---------- 손잡이 ---------- */
knob_d      = 56;
knob_h      = 18;
knob_lobes  = 8;

$fn = 96;
thr_seg_per_turn = 72;     // 나사 단면 분할 수
thr_slices_per_p = 24;     // 피치당 슬라이스 수

/* ================= 파생값 ================= */
nut_len   = end_wall + boss_len;
thr_len   = nut_len + travel;          // 수나사 길이
sl_id     = barrel_od + sleeve_clr;
sl_od     = sl_id + 2*wall;

/* ================= 나사산 ================= */
// 축방향 프로파일 (0~1): 골 0.3, 플랭크 0.2, 산 0.3, 플랭크 0.2 (플랭크 약 63° → 세워서 서포트 없이 출력)
function prof(u) =
    u < 0.30 ? 0 :
    u < 0.50 ? (u-0.30)/0.20 :
    u < 0.80 ? 1 :
               1 - (u-0.80)/0.20;

function thr_section(rmin, h, n) =
    [for (i=[0:n-1]) let(a=360*i/n, r=rmin + h*prof(i/n)) [r*cos(a), r*sin(a)]];

// 오른나사(시계방향으로 조임)
module thread(d, p, h, len, extra=0) {
    rmin = d/2 - h + extra;
    linear_extrude(height=len, twist=-360*len/p, slices=ceil(len/p*thr_slices_per_p), convexity=10)
        polygon(thr_section(rmin, h, thr_seg_per_turn));
}

/* ================= 1) 하우징 ================= */
module housing() {
    ear_w = 12; ear_x = 11; ear_h = 14;
    ear_z0 = -sleeve_len + 2;
    difference() {
        union() {
            translate([0,0,-sleeve_len]) cylinder(d=sl_od, h=sleeve_len+end_wall);
            translate([0,0,end_wall-0.01]) cylinder(d=boss_d, h=boss_len);
            // 보스 아래 보강 (45°)
            translate([0,0,end_wall-0.01]) cylinder(d1=sl_od, d2=boss_d, h=(sl_od-boss_d)/2);
            // 클램프 귀 (출력 시 서포트 없도록 45° 경사)
            for (s=[-1,1]) hull() {
                translate([sl_od/2-3, s>0 ? slot_w/2 : -slot_w/2-ear_w/2, ear_z0])
                    cube([ear_x+3, ear_w/2, ear_h]);
                translate([sl_od/2-3, s>0 ? slot_w/2 : -slot_w/2-ear_w/2, ear_z0])
                    cube([0.1, ear_w/2, ear_h+ear_x+3]);
            }
        }
        // 몸통 들어가는 구멍 (입구 모따기)
        translate([0,0,-sleeve_len-1]) cylinder(d=sl_id, h=sleeve_len+1);
        translate([0,0,-sleeve_len-0.01]) cylinder(d1=sl_id+2, d2=sl_id, h=1);
        // 암나사 (+입구 모따기)
        translate([0,0,-0.5]) thread(thr_d, thr_p, thr_h, nut_len+1, thr_clr);
        translate([0,0,nut_len-1.2]) cylinder(d1=thr_d-2*thr_h+2*thr_clr, d2=thr_d+2*thr_clr+1.2, h=1.21);
        translate([0,0,-0.01]) cylinder(d2=thr_d-2*thr_h+2*thr_clr, d1=thr_d+2*thr_clr+1.2, h=1.21);
        // 클램프 슬릿
        translate([0, -slot_w/2, -sleeve_len-1]) cube([sl_od, slot_w, sleeve_len+1]);
        // 볼트 / 너트 / 머리
        bz = ear_z0 + ear_h/2; bx = sl_od/2 + ear_x/2 + 0.5;
        translate([bx, 0, bz]) rotate([90,0,0]) {
            cylinder(d=bolt_d, h=40, center=true);
            translate([0,0, slot_w/2+ear_w/2-nut_t+0.01]) rotate([0,0,30]) cylinder(d=nut_af/cos(30), h=20, $fn=6);
            translate([0,0,-(slot_w/2+ear_w/2-3)-20]) cylinder(d=8, h=20);
        }
    }
}

/* ================= 2) 손잡이 + 수나사 ================= */
module knob() {
    difference() {
        hull() {
            cylinder(d=knob_d-4, h=0.01);
            translate([0,0,2]) cylinder(d=knob_d, h=knob_h-4);
            translate([0,0,knob_h-0.01]) cylinder(d=knob_d-4, h=0.01);
        }
        for (i=[0:knob_lobes-1]) rotate([0,0,i*360/knob_lobes])
            translate([knob_d/2+3.5, 0, -1]) cylinder(d=14, h=knob_h+2);
    }
}

module screw() {
    // 손잡이가 아래(z=0), 나사가 위로. 출력도 이 방향 그대로.
    knob();
    // 손잡이-나사 연결부 보강
    translate([0,0,knob_h-0.01]) cylinder(d1=thr_d+8, d2=thr_d-2*thr_h, h=5);
    intersection() {
        translate([0,0,knob_h-0.01]) thread(thr_d, thr_p, thr_h, thr_len);
        // 나사 끝 모따기 (암나사에 잘 물리도록)
        union() {
            translate([0,0,knob_h-0.02]) cylinder(d=thr_d+1, h=thr_len-thr_h-1);
            translate([0,0,knob_h+thr_len-thr_h-1.03]) cylinder(d1=thr_d+1, d2=thr_d-2*thr_h, h=thr_h+1.03);
        }
    }
    translate([0,0,knob_h]) cylinder(d=thr_d-2*thr_h+0.2, h=thr_len);   // 코어
    // 핀
    translate([0,0,knob_h+thr_len-0.01]) {
        cylinder(d=pin_d, h=pin_len-0.8);
        translate([0,0,pin_len-0.8]) cylinder(d1=pin_d, d2=pin_d-1.6, h=0.8);
    }
}

/* ================= 3) 누름판 ================= */
module pusher() {
    // 평평한 면(z=0)이 밀대 바닥을 누름. 출력도 이 면을 바닥에.
    difference() {
        union() {
            cylinder(d1=pusher_d-1.6, d2=pusher_d, h=0.8);            // 컵 안쪽 R 대응 모따기
            translate([0,0,0.8]) cylinder(d=pusher_d, h=pusher_h-1.6);
            translate([0,0,pusher_h-0.8]) cylinder(d1=pusher_d, d2=pusher_d-1.0, h=0.8);
            // 핀 보스 (컵 밖으로 나오는 부분)
            translate([0,0,pusher_h-0.01]) cylinder(d1=pin_d+10, d2=pin_d+6, h=4);
        }
        // 핀 구멍
        translate([0,0,pusher_h+4-pin_len-0.5]) cylinder(d=pin_d+pin_fit, h=pin_len+1);
        translate([0,0,pusher_h+4-0.6]) cylinder(d1=pin_d+pin_fit, d2=pin_d+pin_fit+1.2, h=0.61);
        // 바닥 중앙 딤플 회피홈
        translate([0,0,-0.01]) cylinder(d=6, h=0.6);
        // 무게/재료 절감 (위쪽 링 홈)
        translate([0,0,3]) difference() {
            cylinder(d=pusher_d-4, h=pusher_h);
            cylinder(d=pin_d+10, h=pusher_h);
        }
    }
}

/* ================= 출력 ================= */
if (part == "housing") rotate([180,0,0]) translate([0,0,-nut_len]) housing();   // 보스가 바닥
else if (part == "screw")  screw();
else if (part == "pusher") pusher();
else if (part == "plate") {
    translate([-45,0,0]) rotate([180,0,0]) translate([0,0,-nut_len]) housing();
    translate([20,0,0]) screw();
    translate([70,0,0]) pusher();
}
else {
    // 조립 미리보기 (나사 절반 전진 상태). 회색 = 구리스건 몸통/금속 밀대
    adv = travel/2;
    %translate([0,0,-120]) difference() {
        cylinder(d=barrel_od, h=120);
        translate([0,0,-1]) cylinder(d=barrel_od-1.2, h=122);
    }
    housing();
    color("orange") translate([0,0,knob_h+thr_len-adv]) rotate([180,0,0]) screw();
    color("green")  translate([0,0,-adv-pusher_h-4]) pusher();
    %translate([0,0,-adv-pusher_h-4-0.9]) difference() {      // 금속 밀대
        cylinder(d=cup_od, h=cup_h);
        translate([0,0,0.9]) cylinder(d=cup_id, h=cup_h);
    }
}
