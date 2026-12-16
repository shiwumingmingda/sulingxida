/// scr_fx
/// 苏灵兮卡牌特效的通用画法与新增演出。
/// 通用画法：柔光、圆环、光芒、火花、环绕光点、法阵、卡牌虚影。
/// 每个函数自己设置并复位混合模式与透明度，调用方不用清理。

// ---------- 通用画法 ----------

// 柔光：几层同心圆叠加
function fx_glow(_x, _y, _r, _col, _a)
{
    gpu_set_blendmode(1);

    for (var i = 0; i < 4; i++)
    {
        draw_set_alpha(_a * (0.34 - i * 0.07));
        draw_set_color(_col);
        draw_circle(_x, _y, _r * (1 - i * 0.2), false);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 椭圆环：线宽用多层叠加，越外越淡
function fx_ring(_x, _y, _rx, _ry, _col, _a, _w)
{
    gpu_set_blendmode(1);
    draw_set_color(_col);

    var ky = _ry / max(_rx, 1);

    for (var i = 0; i < _w; i++)
    {
        draw_set_alpha(_a * (1 - i / (_w + 1)));
        draw_ellipse(_x - _rx - i, _y - _ry - i * ky, _x + _rx + i, _y + _ry + i * ky, true);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 放射光芒
function fx_rays(_x, _y, _n, _r1, _r2, _rot, _col, _a, _w)
{
    gpu_set_blendmode(1);
    draw_set_color(_col);

    for (var i = 0; i < _n; i++)
    {
        var ang = _rot + i * (360 / _n);
        var len = _r2 * (0.75 + 0.25 * sin(i * 2.4 + _rot * 0.05));

        draw_set_alpha(_a);
        draw_line_width(_x + lengthdir_x(_r1, ang), _y + lengthdir_y(_r1, ang),
            _x + lengthdir_x(len, ang), _y + lengthdir_y(len, ang), _w);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 火花：从中心向外飞散，_t 为 0~1 的进度
function fx_sparks(_x, _y, _n, _seed, _t, _r0, _r1, _col, _col2, _a, _size)
{
    gpu_set_blendmode(1);

    for (var i = 0; i < _n; i++)
    {
        var ang = i * (360 / _n) + sin(_seed + i * 1.7) * 22;
        var spd = 0.55 + 0.45 * abs(sin(_seed * 1.3 + i * 2.9));
        var life = clamp(1 - _t * (0.9 + 0.3 * spd), 0, 1);
        if (life <= 0) continue;

        var d = lerp(_r0, _r1 * spd, 1 - sqr(1 - _t));
        var px = _x + lengthdir_x(d, ang);
        var py = _y + lengthdir_y(d, ang) - _t * _t * 40 * spd;

        draw_set_alpha(_a * life);
        draw_set_color((i mod 3 == 0) ? _col2 : _col);
        draw_line_width(px, py, px - lengthdir_x(_size * 2.2 * life, ang),
            py - lengthdir_y(_size * 2.2 * life, ang), _size * life);
        draw_circle(px, py, _size * 0.6 * life, false);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 环绕光点：沿椭圆轨道运行
function fx_motes(_x, _y, _n, _seed, _time, _rx, _ry, _col, _col2, _a, _size)
{
    gpu_set_blendmode(1);

    for (var i = 0; i < _n; i++)
    {
        var ang = _time * (140 + i * 23) + i * (360 / _n) + _seed;
        var k = 0.72 + 0.28 * sin(i * 1.9 + _seed);
        var px = _x + lengthdir_x(_rx * k, ang);
        var py = _y + lengthdir_y(_ry * k, ang);

        draw_set_alpha(_a * 0.30);
        draw_set_color(_col);
        draw_circle(px, py, _size * 2.4, false);
        draw_set_alpha(_a);
        draw_set_color((i mod 2 == 0) ? _col2 : _col);
        draw_circle(px, py, _size, false);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 法阵：外环 + 内环 + 六芒星 + 旋转刻度
function fx_sigil(_x, _y, _r, _rot, _p, _col, _col2, _a)
{
    fx_ring(_x, _y, _r, _r * 0.34, _col, _a * 0.9, 3);
    fx_ring(_x, _y, _r * 0.72, _r * 0.245, _col2, _a * 0.7, 2);

    gpu_set_blendmode(1);

    // 六芒星：两个反向三角形
    for (var tri = 0; tri < 2; tri++)
    {
        var base = _rot * (tri == 0 ? 1 : -1) + tri * 60;

        for (var e = 0; e < 3; e++)
        {
            var a0 = base + e * 120;
            var a1 = base + (e + 1) * 120;

            draw_set_alpha(_a * 0.55);
            draw_set_color(_col2);
            draw_line_width(_x + lengthdir_x(_r * 0.72, a0), _y + lengthdir_y(_r * 0.72 * 0.34, a0),
                _x + lengthdir_x(_r * 0.72, a1), _y + lengthdir_y(_r * 0.72 * 0.34, a1), 2);
        }
    }

    // 外环刻度
    for (var i = 0; i < 16; i++)
    {
        var ang = _rot * 0.5 + i * 22.5;
        var inner = (i mod 4 == 0) ? 0.84 : 0.92;

        draw_set_alpha(_a * 0.6);
        draw_set_color(_col);
        draw_line_width(_x + lengthdir_x(_r * inner, ang), _y + lengthdir_y(_r * inner * 0.34, ang),
            _x + lengthdir_x(_r, ang), _y + lengthdir_y(_r * 0.34, ang), 2);
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 卡牌虚影：旋转的半透明牌面 + 描边 + 中央圆纹
function fx_card_ghost(_x, _y, _w, _h, _ang, _col, _a)
{
    var c = dcos(_ang);
    var s = dsin(_ang);
    var hw = _w * 0.5;
    var hh = _h * 0.5;

    var x1 = _x + (-hw * c + hh * s); var y1 = _y + (-hw * s - hh * c);
    var x2 = _x + ( hw * c + hh * s); var y2 = _y + ( hw * s - hh * c);
    var x3 = _x + ( hw * c - hh * s); var y3 = _y + ( hw * s + hh * c);
    var x4 = _x + (-hw * c - hh * s); var y4 = _y + (-hw * s + hh * c);

    draw_set_alpha(_a * 0.22);
    draw_set_color(_col);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex(x1, y1); draw_vertex(x2, y2); draw_vertex(x3, y3); draw_vertex(x4, y4);
    draw_primitive_end();

    draw_set_alpha(_a * 0.9);
    draw_line_width(x1, y1, x2, y2, 2);
    draw_line_width(x2, y2, x3, y3, 2);
    draw_line_width(x3, y3, x4, y4, 2);
    draw_line_width(x4, y4, x1, y1, 2);

    draw_set_alpha(_a * 0.8);
    draw_circle(_x, _y, min(hw, hh) * 0.32, true);
    draw_circle(_x, _y, min(hw, hh) * 0.12, false);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ---------- 新增演出（_x,_y 为苏灵兮位置，_t 为 0~1 进度，_a 为整体透明度）----------

// 专注：光点向眉心汇聚，随后一圈光环自上而下扫过全身
function fx_focus_aura(_x, _y, _t, _a)
{
    var hx = _x;
    var hy = _y - 150;
    var gather = clamp(_t / 0.45, 0, 1);

    // 汇聚：12 个光点从四周收拢到眉心
    if (gather < 1)
    {
        for (var i = 0; i < 12; i++)
        {
            var ang = i * 30 + _t * 220;
            var d = lerp(150, 6, gather * gather);
            fx_glow(hx + lengthdir_x(d, ang), hy + lengthdir_y(d * 0.8, ang), 7,
                make_color_rgb(120, 190, 255), _a * gather * 0.9);
        }
    }

    // 眉心亮核
    fx_glow(hx, hy, 12 + 26 * sin(gather * pi), make_color_rgb(150, 210, 255), _a * 0.9);
    draw_set_alpha(_a);
    draw_set_color(c_white);
    draw_circle(hx, hy, 4, false);

    // 扫描光环：汇聚完成后自上而下
    var scan = clamp((_t - 0.45) / 0.55, 0, 1);
    if (scan > 0)
    {
        var sy = lerp(hy, _y + 150, scan);
        fx_ring(_x, sy, 70 + 30 * sin(scan * pi), 20 + 8 * sin(scan * pi),
            make_color_rgb(140, 205, 255), _a * (1 - scan * 0.6), 3);
        fx_glow(_x, sy, 26, make_color_rgb(170, 225, 255), _a * 0.5 * (1 - scan));
    }

    // 脚下法阵
    fx_sigil(_x, min(_y + 170, room_height - 330), 120, _t * 90, _t,
        make_color_rgb(110, 175, 255), make_color_rgb(200, 230, 255), _a * 0.7);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 双重咏唱：两层错位的人形光环向两侧拉开，再合回原位
function fx_spell_echo(_x, _y, _t, _a)
{
    var split = sin(clamp(_t / 0.6, 0, 1) * pi);
    var col = make_color_rgb(176, 130, 255);
    var col2 = make_color_rgb(226, 200, 255);

    for (var k = 0; k < 2; k++)
    {
        var ox = ((k == 0) ? -1 : 1) * split * 70;

        // 人形轮廓：头 + 躯干
        draw_set_alpha(_a * 0.55);
        draw_set_color((k == 0) ? col : col2);
        draw_ellipse(_x + ox - 26, _y - 178, _x + ox + 26, _y - 122, true);
        draw_ellipse(_x + ox - 54, _y - 110, _x + ox + 54, _y + 150, true);
        draw_ellipse(_x + ox - 52, _y - 108, _x + ox + 52, _y + 148, true);
    }

    // 合拢瞬间的冲击环
    var hit = clamp((_t - 0.6) / 0.4, 0, 1);
    if (hit > 0)
    {
        fx_ring(_x, _y - 20, 60 + hit * 170, 110 + hit * 200, col2, _a * (1 - hit), 4);
        fx_sparks(_x, _y - 20, 16, 3.1, hit, 30, 210, col, col2, _a, 3);
    }

    fx_glow(_x, _y - 30, 60 + split * 30, col, _a * 0.35);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 保留：金色锁环环绕，手牌虚影被锁在环内
function fx_card_retain(_x, _y, _t, _a)
{
    var col = make_color_rgb(246, 206, 110);
    var col2 = make_color_rgb(255, 240, 190);
    var e = _t * _t * (3 - 2 * _t);
    var cy = _y - 10;

    // 两圈金环
    fx_ring(_x, cy, 130, 46, col, _a * 0.85, 3);
    fx_ring(_x, cy, 130 * dcos(28), 46, col2, _a * 0.45, 2);

    // 环上的锁扣：转到前半圈时更亮
    for (var i = 0; i < 10; i++)
    {
        var ang = _t * 120 + i * 36;
        var lx = _x + lengthdir_x(130, ang);
        var ly = cy + lengthdir_y(46, ang);
        var front = sin(degtorad(ang)) > 0;

        draw_set_alpha(_a * (front ? 0.95 : 0.4));
        draw_set_color(front ? col2 : col);
        draw_roundrect_ext(lx - 6, ly - 4, lx + 6, ly + 4, 3, 3, front);
    }

    // 环内被锁住的三张牌影
    for (var c = 0; c < 3; c++)
    {
        var ca = -18 + (c - 1) * 18;
        fx_card_ghost(_x + (c - 1) * 44, cy - 4 - e * 10, 54, 74,
            ca * (0.4 + 0.6 * e), col2, _a * 0.9);
    }

    // 落锁闪光
    var lock = clamp((_t - 0.55) / 0.25, 0, 1);
    if (lock > 0 && lock < 1)
    {
        fx_glow(_x, cy + 40, 30 + lock * 40, col2, _a * (1 - lock));
        fx_rays(_x, cy + 40, 10, 12, 50 + lock * 40, _t * 60, col2, _a * (1 - lock), 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 初始牌奔涌：火、风、霜、岩四色光球绕身旋转后向外迸发
function fx_starter_rush(_x, _y, _t, _a)
{
    var cols = [make_color_rgb(255, 120, 60), make_color_rgb(110, 230, 150),
        make_color_rgb(110, 190, 255), make_color_rgb(240, 190, 90)];
    var cols2 = [make_color_rgb(255, 220, 160), make_color_rgb(210, 255, 225),
        make_color_rgb(220, 240, 255), make_color_rgb(255, 240, 200)];
    var cy = _y - 20;
    var spin = clamp(_t / 0.6, 0, 1);
    var burst = clamp((_t - 0.6) / 0.4, 0, 1);

    for (var i = 0; i < 4; i++)
    {
        var ang = i * 90 + spin * spin * 540;
        var d = lerp(150, 64, spin) + burst * 240;
        var px = _x + lengthdir_x(d, ang);
        var py = cy + lengthdir_y(d * 0.62, ang);

        // 拖尾
        for (var tr = 1; tr <= 5; tr++)
        {
            var ta = ang - tr * 13 * (1 - burst);
            var td = d - tr * 5;
            fx_glow(_x + lengthdir_x(td, ta), cy + lengthdir_y(td * 0.62, ta),
                11 - tr * 1.6, cols[i], _a * (0.5 - tr * 0.08));
        }

        fx_glow(px, py, 22, cols[i], _a * (1 - burst * 0.5));
        draw_set_alpha(_a);
        draw_set_color(cols2[i]);
        draw_circle(px, py, 6, false);
    }

    if (burst > 0)
    {
        fx_ring(_x, cy, 60 + burst * 230, 40 + burst * 150,
            make_color_rgb(255, 240, 210), _a * (1 - burst), 4);
        fx_sparks(_x, cy, 20, 1.7, burst, 40, 260,
            make_color_rgb(255, 210, 140), c_white, _a, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 倒计时拨动：紫色钟面在身前展开，指针飞速扫过一圈
function fx_countdown_magic(_x, _y, _t, _a)
{
    var col = make_color_rgb(170, 120, 255);
    var col2 = make_color_rgb(230, 210, 255);
    var cx = _x;
    var cy = _y - 40;
    var r = 96 * clamp(_t * 4, 0, 1);
    var rot = _t * 360;

    fx_glow(cx, cy, r * 1.1, col, _a * 0.25);

    if (r > 4)
    {
        // 表盘
        draw_set_alpha(_a * 0.9);
        draw_set_color(col);
        draw_circle(cx, cy, r, true);
        draw_circle(cx, cy, r - 1, true);
        draw_set_alpha(_a * 0.5);
        draw_set_color(col2);
        draw_circle(cx, cy, r * 0.78, true);

        for (var i = 0; i < 12; i++)
        {
            var ang = i * 30;
            var inner = (i mod 3 == 0) ? 0.80 : 0.88;

            draw_set_alpha(_a * 0.8);
            draw_set_color((i mod 3 == 0) ? col2 : col);
            draw_line_width(cx + lengthdir_x(r * inner, ang), cy + lengthdir_y(r * inner, ang),
                cx + lengthdir_x(r * 0.96, ang), cy + lengthdir_y(r * 0.96, ang),
                (i mod 3 == 0) ? 3 : 2);
        }

        // 指针：分针快，时针慢
        draw_set_alpha(_a);
        draw_set_color(col2);
        draw_line_width(cx, cy, cx + lengthdir_x(r * 0.86, rot - 90), cy + lengthdir_y(r * 0.86, rot - 90), 3);
        draw_set_color(c_white);
        draw_line_width(cx, cy, cx + lengthdir_x(r * 0.56, rot * 0.25 - 90), cy + lengthdir_y(r * 0.56, rot * 0.25 - 90), 4);
        draw_circle(cx, cy, 6, false);
    }

    // 归零时的波纹
    var done = clamp((_t - 0.7) / 0.3, 0, 1);
    if (done > 0)
    {
        fx_ring(cx, cy, r + done * 120, r + done * 120, col2, _a * (1 - done), 4);
        fx_sparks(cx, cy, 14, 2.3, done, r * 0.6, r * 2.0, col, col2, _a, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 魔力盛宴：四张牌影自法阵升起，随后化作回复光点
function fx_feast_of_magic(_x, _y, _t, _a)
{
    var gold = make_color_rgb(246, 206, 110);
    var gold2 = make_color_rgb(255, 240, 190);
    var green = make_color_rgb(120, 235, 150);
    var cy = min(_y + 150, room_height - 330);
    var gone = clamp((_t - 0.75) / 0.25, 0, 1);

    fx_sigil(_x, cy, 150, _t * 70, _t, gold, gold2, _a * 0.8);

    for (var i = 0; i < 4; i++)
    {
        var rise = clamp((_t - i * 0.07) / 0.6, 0, 1);
        if (rise <= 0) continue;

        var e = rise * rise * (3 - 2 * rise);
        var px = _x + (i - 1.5) * 62 * e;
        var py = lerp(cy - 10, _y - 70, e);

        fx_card_ghost(px, py, 62, 84, (i - 1.5) * 9 * (1 - e), gold2, _a * (1 - gone));
    }

    // 回复光点：绿色十字自脚下升起
    var heal = clamp((_t - 0.35) / 0.65, 0, 1);
    if (heal > 0)
    {
        for (var h = 0; h < 10; h++)
        {
            var hx = _x + sin(h * 2.4 + 1) * 90;
            var hy = lerp(_y + 150, _y - 170, clamp(heal * 1.2 - h * 0.03, 0, 1));
            var hs = 5 + (h mod 3) * 2;

            draw_set_alpha(_a * sin(heal * pi) * 0.9);
            draw_set_color(green);
            draw_line_width(hx - hs, hy, hx + hs, hy, 3);
            draw_line_width(hx, hy - hs, hx, hy + hs, 3);
        }

        fx_glow(_x, _y - 20, 90, green, _a * sin(heal * pi) * 0.22);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 明焰照归途：一盏暖焰在身前亮起，火星沿弧线飞向手牌
function fx_homeward_flame(_x, _y, _t, _a)
{
    var col = make_color_rgb(255, 150, 60);
    var col2 = make_color_rgb(255, 226, 150);
    var fx0 = _x + 70;
    var fy0 = _y - 60;
    var flick = sin(_t * 40) * 3;

    // 灯焰：三层火舌
    fx_glow(fx0, fy0 - 10, 70 + flick, col, _a * 0.45);

    for (var fl = 0; fl < 3; fl++)
    {
        var w = 26 - fl * 8;
        var h = 62 - fl * 16 + flick * (fl + 1) * 0.4;
        var sway = sin(_t * 26 + fl) * (5 - fl);

        draw_set_alpha(_a * 0.9);
        draw_set_color((fl == 0) ? col : ((fl == 1) ? make_color_rgb(255, 190, 90) : col2));
        draw_primitive_begin(pr_trianglefan);
        draw_vertex(fx0, fy0 + 14);
        draw_vertex(fx0 - w, fy0 + 8);
        draw_vertex(fx0 - w * 0.7, fy0 - h * 0.45);
        draw_vertex(fx0 + sway, fy0 - h);
        draw_vertex(fx0 + w * 0.7, fy0 - h * 0.45);
        draw_vertex(fx0 + w, fy0 + 8);
        draw_primitive_end();
    }

    // 归途火星：沿弧线飞向手牌区
    var tx = room_width * 0.5;
    var ty = room_height - 150;

    for (var i = 0; i < 14; i++)
    {
        var u = clamp(_t * 1.25 - i * 0.045, 0, 1);
        if (u <= 0 || u >= 1) continue;

        var e = u * u * (3 - 2 * u);
        var px = lerp(fx0, tx + (i - 7) * 26, e);
        var py = lerp(fy0, ty, e) - sin(e * pi) * (150 + i * 6);

        fx_glow(px, py, 9, col, _a * 0.9);
        draw_set_alpha(_a);
        draw_set_color(col2);
        draw_circle(px, py, 2.5, false);
    }

    // 抽牌落点：两张牌影
    var land = clamp((_t - 0.7) / 0.3, 0, 1);
    if (land > 0)
    {
        for (var c = 0; c < 2; c++)
        {
            fx_card_ghost(tx + (c - 0.5) * 90, ty - 20 - sin(land * pi) * 20, 70, 96,
                (c - 0.5) * 14, col2, _a * (1 - land * 0.5));
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 烛火：蓝金色烛焰在头顶燃起，护甲光环自脚下合拢
function fx_candle_flame(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var gold = make_color_rgb(255, 210, 120);
    var hx = _x;
    var hy = _y - 255;
    var flick = sin(_t * 44) * 2.5;
    var grow = clamp(_t * 3.5, 0, 1);

    // 烛身
    draw_set_alpha(_a * 0.9);
    draw_set_color(make_color_rgb(236, 228, 208));
    draw_roundrect_ext(hx - 9, hy, hx + 9, hy + 46 * grow, 4, 4, false);
    draw_set_color(make_color_rgb(196, 184, 160));
    draw_roundrect_ext(hx - 9, hy + 40 * grow, hx + 9, hy + 46 * grow, 3, 3, false);

    // 烛焰
    fx_glow(hx, hy - 22, 64 + flick * 2, blue, _a * 0.5);

    for (var fl = 0; fl < 3; fl++)
    {
        var w = 17 - fl * 5;
        var h = (44 - fl * 12) * grow + flick;
        var sway = sin(_t * 30 + fl * 1.3) * 3;

        draw_set_alpha(_a * 0.92);
        draw_set_color((fl == 0) ? blue : ((fl == 1) ? make_color_rgb(170, 225, 255) : c_white));
        draw_primitive_begin(pr_trianglefan);
        draw_vertex(hx, hy);
        draw_vertex(hx - w, hy - 6);
        draw_vertex(hx - w * 0.6, hy - h * 0.5);
        draw_vertex(hx + sway, hy - h);
        draw_vertex(hx + w * 0.6, hy - h * 0.5);
        draw_vertex(hx + w, hy - 6);
        draw_primitive_end();
    }

    // 护甲光环：自脚下升起并合拢
    var rise = clamp((_t - 0.2) / 0.8, 0, 1);
    if (rise > 0)
    {
        for (var k = 0; k < 3; k++)
        {
            var ry = lerp(min(_y + 170, room_height - 330), _y - 150, clamp(rise * 1.15 - k * 0.12, 0, 1));
            fx_ring(_x, ry, 96 - k * 14, 26 - k * 3, (k == 1) ? gold : blue,
                _a * (1 - rise * 0.55) * 0.8, 3);
        }

        fx_motes(_x, _y - 10, 8, 1.3, _t * 2.2, 100, 150, blue, gold, _a * (1 - rise * 0.5), 3.5);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 元素余烬：四色余烬在身周缓缓升起，脚下留着一圈将熄的火环
function fx_element_ember(_x, _y, _t, _a)
{
    var cols = [make_color_rgb(255, 120, 60), make_color_rgb(110, 230, 150),
        make_color_rgb(110, 190, 255), make_color_rgb(240, 190, 90)];
    var cy = min(_y + 150, room_height - 330);

    fx_ring(_x, cy, 130, 40, make_color_rgb(255, 150, 70), _a * (1 - _t) * 0.8, 3);

    for (var i = 0; i < 22; i++)
    {
        var ph = frac(_t * 0.9 + i * 0.137);
        var ang = i * 47.3 + sin(_t * 3 + i) * 20;
        var d = 40 + (i mod 5) * 22;
        var px = _x + lengthdir_x(d, ang);
        var py = cy - ph * 330 + sin(_t * 6 + i * 1.7) * 10;
        var life = sin(ph * pi);

        fx_glow(px, py, 7 + (i mod 3) * 2, cols[i mod 4], _a * life * 0.85);
        draw_set_alpha(_a * life);
        draw_set_color(c_white);
        draw_circle(px, py, 1.6, false);
    }

    fx_glow(_x, _y - 20, 110, make_color_rgb(255, 170, 90), _a * 0.16 * (1 - _t));

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星星之火：一点星火在胸口亮起，暖色光晕随呼吸起伏
function fx_star_spark(_x, _y, _t, _a)
{
    var warm = make_color_rgb(255, 200, 110);
    var warm2 = make_color_rgb(255, 240, 200);
    var cx = _x;
    var cy = _y - 50;
    var e = sin(_t * pi);
    var r = 16 + e * 22;

    fx_glow(cx, cy, 80 + e * 50, warm, _a * 0.4);

    // 四芒星：外层长芒 + 内层短芒
    for (var k = 0; k < 2; k++)
    {
        var len = (k == 0) ? r * 2.4 : r * 1.3;
        var w = (k == 0) ? r * 0.34 : r * 0.26;

        draw_set_alpha(_a * 0.95);
        draw_set_color((k == 0) ? warm : warm2);
        draw_primitive_begin(pr_trianglefan);
        draw_vertex(cx, cy);

        for (var i = 0; i < 8; i++)
        {
            var ang = _t * 60 + i * 45;
            var d = (i mod 2 == 0) ? len : w;
            draw_vertex(cx + lengthdir_x(d, ang), cy + lengthdir_y(d, ang));
        }

        draw_primitive_end();
    }

    // 上升的暖色光点
    for (var i = 0; i < 12; i++)
    {
        var ph = frac(_t * 1.1 + i * 0.173);
        var ang = i * 61 + _t * 40;
        var d = 36 + (i mod 4) * 18;

        fx_glow(cx + lengthdir_x(d, ang), cy + 80 - ph * 240, 6, warm, _a * sin(ph * pi) * 0.8);
    }

    // 脚下暖环
    fx_ring(_x, _y + 150, 110 + e * 30, 32 + e * 8, warm, _a * 0.6, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 聚精会神：三颗星沿倾斜轨道环绕，护甲光环随之成形
function fx_star_orbit(_x, _y, _t, _a)
{
    var cyan = make_color_rgb(120, 220, 255);
    var white = make_color_rgb(230, 248, 255);
    var cy = _y - 30;
    var e = _t * _t * (3 - 2 * _t);

    for (var k = 0; k < 3; k++)
    {
        var tilt = (k - 1) * 24;
        var rx = 140 - k * 16;
        var ry = 44 - k * 6;
        var ct = dcos(tilt);
        var st = dsin(tilt);

        // 用短线段画倾斜椭圆
        draw_set_alpha(_a * 0.35);
        draw_set_color(cyan);

        for (var s = 0; s < 40; s++)
        {
            var a0 = s * 9;
            var a1 = (s + 1) * 9;
            var x0 = lengthdir_x(rx, a0); var y0 = lengthdir_y(ry, a0);
            var x1 = lengthdir_x(rx, a1); var y1 = lengthdir_y(ry, a1);

            draw_line_width(_x + x0 * ct - y0 * st, cy + x0 * st + y0 * ct,
                _x + x1 * ct - y1 * st, cy + x1 * st + y1 * ct, 1.5);
        }

        // 轨道上的星
        var ang = _t * (300 + k * 60) + k * 120;
        var sx0 = lengthdir_x(rx, ang);
        var sy0 = lengthdir_y(ry, ang);
        var sx = _x + sx0 * ct - sy0 * st;
        var sy = cy + sx0 * st + sy0 * ct;

        fx_glow(sx, sy, 20, cyan, _a * 0.9);
        draw_set_alpha(_a);
        draw_set_color(white);
        draw_circle(sx, sy, 5, false);
        draw_line_width(sx - 11, sy, sx + 11, sy, 2);
        draw_line_width(sx, sy - 11, sx, sy + 11, 2);
    }

    // 护甲光环
    fx_ring(_x, cy, 110 * e + 30, 150 * e + 40, cyan, _a * 0.7 * (1 - _t * 0.5), 3);
    fx_glow(_x, cy, 70, cyan, _a * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 休闲时光：手牌虚影一张张飞散，化作费用光点回到身上
function fx_leisure_discard(_x, _y, _t, _a)
{
    var teal = make_color_rgb(110, 230, 215);
    var teal2 = make_color_rgb(210, 255, 248);
    var hx = room_width * 0.5;
    var hy = room_height - 150;

    // 飞散的牌影
    for (var i = 0; i < 6; i++)
    {
        var u = clamp((_t - i * 0.05) / 0.5, 0, 1);
        if (u <= 0 || u >= 1) continue;

        var dir = (i mod 2 == 0) ? -1 : 1;
        var px = hx + (i - 2.5) * 70 + dir * u * 160;
        var py = hy - sin(u * pi) * (120 + i * 14) - u * 60;

        fx_card_ghost(px, py, 60, 82, dir * u * 50, teal2, _a * (1 - u));
    }

    // 费用光点：自手牌区汇聚到角色
    for (var i = 0; i < 10; i++)
    {
        var u = clamp((_t - 0.3 - i * 0.03) / 0.55, 0, 1);
        if (u <= 0 || u >= 1) continue;

        var e = u * u * (3 - 2 * u);
        var px = lerp(hx + (i - 4.5) * 60, _x, e);
        var py = lerp(hy, _y - 40, e) - sin(e * pi) * 120;

        fx_glow(px, py, 12, teal, _a * 0.9);
        draw_set_alpha(_a);
        draw_set_color(teal2);
        draw_circle(px, py, 3, false);
    }

    // 获得费用的收束光环
    var gain = clamp((_t - 0.75) / 0.25, 0, 1);
    if (gain > 0)
    {
        fx_ring(_x, _y - 40, 150 - gain * 90, 190 - gain * 120, teal2, _a * (1 - gain * 0.4), 3);
        fx_glow(_x, _y - 40, 60 + gain * 40, teal, _a * 0.4);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}


// 火球、风刃、霜落、岩盾。时间只由 Step 推进，前后两次绘制共用同一轨道。
function fx_resonance_spirits(_x, _y, _time, _pulse, _element, _front)
{
    var old_a = draw_get_alpha();
    var old_c = draw_get_color();
    var u = clamp(_time / 48, 0, 1);
    var settle = sqr(1-u);
    var bloom = sin(pi*u);
    var beat = sin(pi*_pulse);
    var cy = _y + 82 - 58*settle;
    var rx = 87 + 37*settle - 23*bloom;
    var ry = 21 + 31*settle;
    if (_front && (u < 1 || beat > 0))
    {
        var wave = u < 1 ? clamp((u-0.45)/0.55,0,1) : 1-_pulse;
        var rad = 53 + wave*48;
        draw_set_color(make_color_rgb(255,220,149));
        draw_set_alpha(sin(pi*wave)*(u < 1 ? 0.43 : 0.2));
        draw_ellipse(_x-rad,cy-rad*0.24,_x+rad,cy+rad*0.24,true);
    }
    for (var k = 0; k < 4; k++)
    {
        var theta = _time*pi/210 + k*pi/2 - 0.65 - settle*3.8;
        var depth_z = sin(theta);
        if ((depth_z >= 0) != _front) continue;
        var hit = beat*(_element == k+1 ? 1 : (_element == 0 ? 0.42 : 0));
        var phase = _time*0.11+k*2;
        var px = _x + rx*cos(theta);
        var py = cy + ry*depth_z + sin(phase*0.5)*4 - hit*10;
        var size_r = 0.92 + 0.13*depth_z + 0.55*bloom + 0.38*hit;
        var opacity = min(1,0.63+depth_z*0.12+0.08*sin(phase)+0.32*bloom+0.26*hit)*min(1,(_time+1)/6);
        var tint = [make_color_rgb(255,102,37),make_color_rgb(69,214,158),make_color_rgb(45,162,248),make_color_rgb(209,137,59)];
        var base_col = tint[k];
        var light_col = merge_color(base_col,c_white,0.76);
        draw_set_color(base_col);
        for (var g = 1; g <= 3; g++)
        {
            draw_set_alpha(opacity*0.052);
            draw_circle(px,py,(7+g*4)*size_r,false);
        }
        // 沿椭圆回溯，风有两缕分叉，水带有一条白色波峰。
        var reach = (k == 1 ? 0.86 : (k == 2 ? 0.58 : 0.22)) + bloom*0.85;
        var strands = k == 1 || k == 2 ? 2 : 1;
        for (var strand = 0; strand < strands; strand++)
        {
            var lx = px;
            var ly = py;
            for (var n = 1; n <= 14; n++)
            {
                var q = n/14;
                var ang = theta - reach*q;
                var nx = px + rx*(cos(ang)-cos(theta));
                var ny = py + ry*(sin(ang)-depth_z) + sin(q*pi)*(sin(phase+q*6)*4-strand*(k == 1 ? 9 : 3));
                draw_set_color(strand == 1 ? light_col : base_col);
                draw_set_alpha(opacity*(1-q)*(k == 3 ? 0.28 : 0.86));
                draw_line_width(lx,ly,nx,ny,max(0.6,(strand == 1 ? 1.4 : (k == 2 ? 6 : 2.6))*size_r*(1-q)));
                lx = nx;
                ly = ny;
            }
        }
        draw_set_alpha(opacity);
        switch (k)
        {
            case 0:
                // 三股火舌由根部向尖端逐渐收束。
                for (var flame = -1; flame <= 1; flame++)
                {
                    for (var h = 0; h < 9; h++)
                    {
                        var p = h/9;
                        var sway = sin(phase*2-p*4+flame)*p*4;
                        draw_set_color(merge_color(make_color_rgb(255,226,100),base_col,p));
                        draw_circle(px+(flame*(4+p*2)+sway)*size_r,py+(3-p*(19-abs(flame)*7))*size_r,(1-p)*(5-abs(flame)*2)*size_r,false);
                    }
                }
                draw_set_color(make_color_rgb(255,249,181));
                draw_circle(px,py+size_r,2.7*size_r,false);
                break;
            case 1:
                var tilt = theta + pi/2 + sin(phase)*0.6;
                var vx = cos(tilt)*10*size_r;
                var vy = sin(tilt)*10*size_r;
                draw_set_color(base_col);
                draw_triangle(px-vx,py-vy,px+vx,py+vy,px-vy*0.45,py+vx*0.45,false);
                draw_set_color(light_col);
                draw_triangle(px-vx,py-vy,px+vx,py+vy,px+vy*0.32,py-vx*0.32,false);
                break;
            case 2:
                for (var drop = 0; drop < 3; drop++)
                {
                    var dx = px-drop*9*size_r;
                    var dy = py+sin(phase+drop*1.8)*drop*4;
                    var radius_d = (6-drop*2)*size_r;
                    draw_set_color(base_col);
                    draw_circle(dx,dy,radius_d,false);
                    draw_set_color(light_col);
                    draw_circle(dx-radius_d*0.25,dy-radius_d*0.38,radius_d*0.38,false);
                }
                break;
            case 3:
                for (var rock = 0; rock < 2; rock++)
                {
                    var bx = px+rock*13*size_r;
                    var by = py+rock*(5*sin(phase)-6);
                    var r = (7-rock*3)*size_r;
                    var skew = sin(phase*0.6)*r*0.48;
                    draw_set_color(make_color_rgb(131,77,42));
                    draw_triangle(bx-r,by-r*0.4,bx+r,by-r*0.35,bx+skew,by+r,false);
                    draw_set_color(base_col);
                    draw_triangle(bx-r,by-r*0.4,bx+skew,by+r,bx-r,by+r*0.46,false);
                    draw_set_color(make_color_rgb(255,208,121));
                    draw_triangle(bx-r,by-r*0.4,bx+r,by-r*0.35,bx+skew,by-r,false);
                }
                break;
        }
        draw_set_color(light_col);
        for (var m = 0; m < 2+floor(5*bloom+3*hit); m++)
        {
            var life = frac(_time*0.026+m*0.381+k*0.21);
            draw_set_alpha(opacity*sin(pi*life));
            draw_circle(px+sin(m*17+phase*0.4)*(6+life*11)*size_r,py+(k == 3 ? 1 : -1)*life*(k == 0 ? 30 : 17)*size_r,1.4*size_r*(1-life*0.6),false);
        }
    }
    draw_set_alpha(old_a);
    draw_set_color(old_c);
}
// 风助火势：风化作一缕缕短促的气流和叶片卷向身前的火核，火核被吹得三段暴涨，最后迸出火星
function fx_fireball_enhance(_x, _y, _t, _a)
{
    var cx = _x + 96;
    var cy = _y - 70;
    var wind = make_color_rgb(120, 235, 215);
    var wind2 = make_color_rgb(215, 255, 245);

    // 三段暴涨：每阵风吹到时火核涨一次
    var grow = 0;
    for (var g = 0; g < 3; g++) grow += clamp((_t - g * 0.22) / 0.16, 0, 1);

    var core = 16 + grow * 11;
    var flick = sin(_t * 46) * 2;

    // 三阵风：每阵由许多短促的气流组成，沿螺旋线向火核收拢（不画连续的长条）
    for (var gust = 0; gust < 3; gust++)
    {
        var head = clamp((_t - gust * 0.22) / 0.42, 0, 1);
        if (head <= 0) continue;

        var base = gust * 120 + _t * 200;

        for (var w = 0; w < 14; w++)
        {
            var u = head - w * 0.045 - (w mod 3) * 0.02;
            if (u <= 0 || u >= 1) continue;

            var wa = base + u * 250 + w * 37;
            var wr = lerp(200, core + 10, u);
            var len = 16 + (1 - u) * 22;

            draw_set_alpha(_a * (0.35 + 0.5 * u));
            draw_set_color((w mod 3 == 0) ? wind2 : wind);
            draw_line_width(cx + lengthdir_x(wr, wa), cy + lengthdir_y(wr * 0.62, wa),
                cx + lengthdir_x(wr - len * 0.4, wa - 16), cy + lengthdir_y((wr - len * 0.4) * 0.62, wa - 16),
                1.5 + u * 2.5);
        }

        // 风里的叶片
        for (var leaf = 0; leaf < 5; leaf++)
        {
            var lu = clamp(head - leaf * 0.07, 0, 1);
            if (lu <= 0 || lu >= 1) continue;

            var la = base + lu * 250 + leaf * 53;
            var lr = lerp(200, core + 10, lu);
            var lx = cx + lengthdir_x(lr, la);
            var ly = cy + lengthdir_y(lr * 0.62, la);

            draw_set_alpha(_a * 0.8);
            draw_set_color(wind2);
            draw_ellipse(lx - 5, ly - 2, lx + 5, ly + 2, false);
        }

        // 每次暴涨时火核外圈亮一下
        var pop = clamp((_t - gust * 0.22 - 0.1) / 0.2, 0, 1);
        if (pop > 0 && pop < 1)
        {
            fx_ring(cx, cy, core + pop * 46, (core + pop * 46) * 0.9,
                make_color_rgb(255, 226, 160), _a * (1 - pop) * 0.9, 3);
        }
    }

    // 火核：暗红外壳 + 橙焰 + 亮芯
    fx_glow(cx, cy, core * 2.4 + flick, make_color_rgb(255, 130, 40), _a * 0.5);
    draw_set_alpha(_a * 0.95);
    draw_set_color(make_color_rgb(170, 40, 16));
    draw_circle(cx, cy, core, false);
    draw_set_color(make_color_rgb(255, 120, 30));
    draw_circle(cx - 1, cy - 2, core * 0.78, false);
    draw_set_color(make_color_rgb(255, 205, 90));
    draw_circle(cx - 2, cy - 4, core * 0.5, false);
    draw_set_color(make_color_rgb(255, 250, 220));
    draw_circle(cx - 3, cy - 5, core * 0.24, false);

    // 火舌：被风吹向右上
    for (var tongue = 0; tongue < 5; tongue++)
    {
        var ta = -70 + tongue * 22 + sin(_t * 30 + tongue) * 8;
        var tl = core * (1.3 + (tongue mod 2) * 0.5) + flick;

        draw_set_alpha(_a * 0.85);
        draw_set_color((tongue mod 2 == 0) ? make_color_rgb(255, 150, 40) : make_color_rgb(255, 215, 110));
        draw_line_width(cx + lengthdir_x(core * 0.7, ta), cy + lengthdir_y(core * 0.7, ta),
            cx + lengthdir_x(core * 0.7 + tl, ta - 14), cy + lengthdir_y(core * 0.7 + tl, ta - 14),
            max(2, core * 0.28));
    }

    // 收尾：火星向上迸散
    var burst = clamp((_t - 0.7) / 0.3, 0, 1);
    if (burst > 0)
    {
        fx_ring(cx, cy, core + burst * 150, (core + burst * 150) * 0.62,
            make_color_rgb(255, 220, 150), _a * (1 - burst), 4);
        fx_sparks(cx, cy, 18, 2.9, burst, core, 230,
            make_color_rgb(255, 150, 50), make_color_rgb(255, 240, 190), _a, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 风息庭：大范围的风之庭域——地面风环、多层羽片、螺旋上升的叶片与风柱
// _time 连续时间（秒）；_grow 展开进度 0~1；_pulse 触发脉冲 0~1；_a 整体透明度
// _part：-1 全部（施放演出）；1 仅身后那一层；2 仅身前那一层（角色 Draw 事件用，保证身体遮挡）
function fx_wind_garden(_x, _y, _time, _grow, _pulse, _a, _part = -1)
{
    var cols = [make_color_rgb(75, 165, 205), make_color_rgb(105, 210, 225),
        make_color_rgb(190, 235, 235), make_color_rgb(225, 248, 245)];
    var g = _grow * _grow * (3 - 2 * _grow);
    var R = 430 * g * (1 + _pulse * 0.12);
    var k = 0.30;

    if (R < 4) return;

    var part_all = (_part == -1);
    var part_back = part_all || (_part == 1);
    var part_front = part_all || (_part == 2);

    // 地面风环：三道有缺口的环，各自反向旋转；环的后半圈同样交给身后层，避免压在身上
    for (var ring = 0; ring < 3; ring++)
    {
        var rr = R * (0.5 + ring * 0.25);
        var dir = (ring mod 2 == 0) ? 1 : -1;
        var base = _time * (24 + ring * 9) * dir + ring * 70;

        for (var seg = 0; seg < 36; seg++)
        {
            if ((seg + ring * 2) mod 9 >= 7) continue;

            var a0 = base + seg * 10;
            var a1 = a0 + 10;
            var seg_front = (lengthdir_y(rr * k, (a0 + a1) * 0.5) >= 0);

            if (!part_all && (seg_front != (_part == 2))) continue;

            draw_set_alpha(_a * (0.22 + ring * 0.10 + _pulse * 0.2) * (seg_front ? 1 : 0.7));
            draw_set_color(cols[ring]);
            draw_line_width(_x + lengthdir_x(rr, a0), _y + lengthdir_y(rr * k, a0),
                _x + lengthdir_x(rr, a1), _y + lengthdir_y(rr * k, a1), 2 + ring * 1.2);
        }
    }

    // 风柱：螺旋上升的叶片，越高越细
    for (var leaf = 0; leaf < 26; leaf++)
    {
        var ph = frac(_time * 0.3 + leaf * 0.071);
        var lr = R * 0.42 * (1 - ph * 0.72);
        var la = _time * (95 + (leaf mod 5) * 14) + leaf * 137;
        var lx = _x + lengthdir_x(lr, la);
        var ly = _y - ph * 430 + lengthdir_y(lr * k, la);
        var dz = sin(degtorad(la));

        if (dz > 0) { if (!part_front) continue; }
        else { if (!part_back) continue; }

        var leaf_dim = (dz > 0) ? 1 : 0.6;
        var ls = 0.7 + 0.5 * dz;
        var ld = la + 90;

        draw_set_alpha(_a * sin(ph * pi) * (0.55 + 0.35 * dz) * leaf_dim);
        draw_set_color(cols[leaf mod 4]);
        draw_triangle(lx + lengthdir_x(9 * ls, ld), ly + lengthdir_y(5 * ls, ld),
            lx + lengthdir_x(3 * ls, ld + 90), ly + lengthdir_y(3 * ls, ld + 90),
            lx - lengthdir_x(7 * ls, ld), ly - lengthdir_y(4 * ls, ld), false);
        draw_triangle(lx + lengthdir_x(9 * ls, ld), ly + lengthdir_y(5 * ls, ld),
            lx + lengthdir_x(3 * ls, ld - 90), ly + lengthdir_y(3 * ls, ld - 90),
            lx - lengthdir_x(7 * ls, ld), ly - lengthdir_y(4 * ls, ld), false);
    }

    // 羽片：三层高度不同的轨道，近大远小
    for (var wg_f = 0; wg_f < 9; wg_f++)
    {
        var wg_lyr = wg_f mod 3;
        var wg_fr = R * (0.34 + wg_lyr * 0.2);
        var wg_fa = _time * (40 + wg_lyr * 16) * ((wg_lyr == 1) ? -1 : 1) + wg_f * 40;
        var wg_x = _x + lengthdir_x(wg_fr, wg_fa);
        var wg_y = _y - 30 - wg_lyr * 70 + lengthdir_y(wg_fr * k, wg_fa);
        var wg_d = sin(degtorad(wg_fa));

        if (wg_d > 0) { if (!part_front) continue; }
        else { if (!part_back) continue; }

        var wg_dim = (wg_d > 0) ? 1 : 0.6;
        var wg_s = 0.75 + 0.45 * wg_d;
        var wg_t = wg_fa + 90 * ((wg_lyr == 1) ? -1 : 1);

        // 主羽轴 + 两侧羽枝
        draw_set_alpha(_a * (0.6 + 0.3 * wg_d) * wg_dim);
        draw_set_color(cols[wg_f mod 4]);
        draw_line_width(wg_x - lengthdir_x(16 * wg_s, wg_t), wg_y - lengthdir_y(10 * wg_s, wg_t),
            wg_x + lengthdir_x(16 * wg_s, wg_t), wg_y + lengthdir_y(10 * wg_s, wg_t), 3 * wg_s);
        draw_set_color(cols[3]);
        draw_line_width(wg_x - lengthdir_x(10 * wg_s, wg_t + 28), wg_y - lengthdir_y(6 * wg_s, wg_t + 28),
            wg_x + lengthdir_x(12 * wg_s, wg_t + 28), wg_y + lengthdir_y(7 * wg_s, wg_t + 28), 1.4 * wg_s);
        draw_line_width(wg_x - lengthdir_x(10 * wg_s, wg_t - 28), wg_y - lengthdir_y(6 * wg_s, wg_t - 28),
            wg_x + lengthdir_x(12 * wg_s, wg_t - 28), wg_y + lengthdir_y(7 * wg_s, wg_t - 28), 1.4 * wg_s);
    }

    if (!part_front)
    {
        draw_set_alpha(1);
        draw_set_color(c_white);
        return;
    }

    // 中心上升气流
    for (var st = 0; st < 5; st++)
    {
        var sph = frac(_time * 0.45 + st * 0.2);
        var sy0 = _y - sph * 380;
        var sw = 26 + sin(sph * pi) * 46;

        draw_set_alpha(_a * sin(sph * pi) * 0.35);
        draw_set_color(cols[2]);
        draw_ellipse(_x - sw, sy0 - 10, _x + sw, sy0 + 10, true);
    }

    // 触发脉冲：一圈亮环向外推开
    if (_pulse > 0)
    {
        fx_ring(_x, _y, R * (0.6 + _pulse * 0.5), R * k * (0.6 + _pulse * 0.5),
            cols[3], _a * (1 - _pulse) * 0.9, 4);
    }

    fx_glow(_x, _y - 10, 90 + _pulse * 40, cols[1], _a * 0.22);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星火与燎原（施放）：一粒火星落在脚边，随后火线贴着地面向四周燎开
function fx_starfire_surge(_x, _y, _t, _a)
{
    var fy = _y + 150;
    var fire = make_color_rgb(255, 112, 35);
    var fire2 = make_color_rgb(255, 232, 165);

    // 火星下落
    var drop = clamp(_t / 0.22, 0, 1);
    var spark_y = lerp(_y - 260, fy, drop * drop);

    fx_glow(_x, spark_y, 26, fire, _a * 0.9);
    draw_set_alpha(_a);
    draw_set_color(fire2);
    draw_circle(_x, spark_y, 4, false);

    if (drop < 1)
    {
        draw_set_alpha(_a * 0.5);
        draw_set_color(fire);
        draw_line_width(_x, spark_y - 46, _x, spark_y, 3);
    }

    // 火线：落地后向四周燎开
    var spread = clamp((_t - 0.22) / 0.5, 0, 1);
    if (spread > 0)
    {
        var e = 1 - sqr(1 - spread);
        var R = 380 * e;
        var k = 0.26;
        var cool = 1 - clamp((_t - 0.75) / 0.25, 0, 1);

        // 地面焦痕
        draw_set_alpha(_a * 0.22 * cool);
        draw_set_color(make_color_rgb(120, 30, 12));
        draw_ellipse(_x - R, fy - R * k, _x + R, fy + R * k, false);

        // 火舌沿火线排列
        for (var i = 0; i < 28; i++)
        {
            var ang = i * (360 / 28);
            var px = _x + lengthdir_x(R, ang);
            var py = fy + lengthdir_y(R * k, ang);
            var dz = sin(degtorad(ang));
            var hgt = (26 + (i mod 4) * 12) * (0.6 + 0.6 * dz) * (0.5 + 0.5 * e);
            var sway = sin(_t * 34 + i * 1.9) * 6;
            var w = 9 + (i mod 3) * 3;

            draw_set_alpha(_a * 0.9);
            draw_set_color(fire);
            draw_triangle(px - w, py, px + w, py, px + sway, py - hgt, false);
            draw_set_color(make_color_rgb(255, 170, 60));
            draw_triangle(px - w * 0.6, py, px + w * 0.6, py, px + sway * 0.7, py - hgt * 0.66, false);
            draw_set_color(fire2);
            draw_triangle(px - w * 0.28, py, px + w * 0.28, py, px + sway * 0.4, py - hgt * 0.36, false);
        }

        fx_ring(_x, fy, R, R * k, fire2, _a * 0.55 * cool, 3);
    }

    // 升腾的火星
    var embers = clamp((_t - 0.3) / 0.7, 0, 1);
    if (embers > 0)
    {
        for (var e2 = 0; e2 < 18; e2++)
        {
            var ph = frac(embers * 1.2 + e2 * 0.137);
            var ex = _x + sin(e2 * 2.3) * 320 * (0.3 + 0.7 * ph);
            var ey = fy - ph * (160 + (e2 mod 5) * 40);

            fx_glow(ex, ey, 7, fire, _a * sin(ph * pi) * 0.8);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星火与燎原（常驻）：脚边一圈不灭的低矮火苗，触发时整圈火舌窜高
function fx_starfire(_x, _y, _time, _grow, _pulse, _a)
{
    var fy = _y + 150;
    var fire = make_color_rgb(255, 112, 35);
    var fire2 = make_color_rgb(255, 232, 165);
    var R = 150 * _grow;
    var k = 0.26;
    var boost = 1 + _pulse * 1.6;

    fx_glow(_x, fy, 120, fire, _a * (0.16 + _pulse * 0.2));

    for (var i = 0; i < 12; i++)
    {
        var ang = i * 30 + sin(_time * 0.6 + i) * 6;
        var px = _x + lengthdir_x(R, ang);
        var py = fy + lengthdir_y(R * k, ang);
        var dz = sin(degtorad(ang));
        var hgt = (16 + (i mod 3) * 8) * (0.6 + 0.5 * dz) * boost;
        var sway = sin(_time * 9 + i * 1.9) * 4;
        var w = 7 + (i mod 2) * 3;

        draw_set_alpha(_a * (0.6 + 0.3 * dz));
        draw_set_color(fire);
        draw_triangle(px - w, py, px + w, py, px + sway, py - hgt, false);
        draw_set_color(fire2);
        draw_triangle(px - w * 0.4, py, px + w * 0.4, py, px + sway * 0.5, py - hgt * 0.5, false);
    }

    // 飘升的火星
    for (var e2 = 0; e2 < 10; e2++)
    {
        var ph = frac(_time * 0.5 + e2 * 0.173);
        var ex = _x + sin(e2 * 2.3 + _time * 0.4) * 140;
        var ey = fy - ph * 190;

        fx_glow(ex, ey, 6, fire, _a * sin(ph * pi) * 0.75);
    }

    // 触发时火线向外一扩
    if (_pulse > 0)
    {
        fx_ring(_x, fy, R + _pulse * 170, (R + _pulse * 170) * k, fire2, _a * (1 - _pulse) * 0.8, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 风回：青色的风在脚底盘旋成护体的风旋，夹着几片叶子向上卷
function fx_wind_return(_x, _y, _t, _a)
{
    var fy = min(_y + 160, room_height - 330);
    var wind = make_color_rgb(110, 230, 215);
    var wind2 = make_color_rgb(215, 255, 248);
    var grow = clamp(_t / 0.3, 0, 1);
    var R = 150 * grow;
    var k = 0.30;

    fx_glow(_x, fy, 110 * grow, wind, _a * 0.25);

    // 三道贴地的风环，转速不同
    for (var ring = 0; ring < 3; ring++)
    {
        var rr = R * (0.55 + ring * 0.22);
        var base = _t * (300 + ring * 90) * ((ring == 1) ? -1 : 1) + ring * 80;

        for (var seg = 0; seg < 30; seg++)
        {
            if ((seg + ring) mod 6 >= 4) continue;

            var a0 = base + seg * 12;
            var a1 = a0 + 12;

            draw_set_alpha(_a * (0.35 + ring * 0.15) * (1 - clamp((_t - 0.75) / 0.25, 0, 1) * 0.5));
            draw_set_color((seg mod 3 == 0) ? wind2 : wind);
            draw_line_width(_x + lengthdir_x(rr, a0), fy + lengthdir_y(rr * k, a0),
                _x + lengthdir_x(rr, a1), fy + lengthdir_y(rr * k, a1), 2 + ring * 1.3);
        }
    }

    // 向上卷起的风丝
    for (var s = 0; s < 8; s++)
    {
        var ph = frac(_t * 1.3 + s * 0.125);
        var sa = s * 45 + _t * 260;
        var sr = R * (0.9 - ph * 0.5);

        draw_set_alpha(_a * sin(ph * pi) * 0.8);
        draw_set_color(wind2);
        draw_line_width(_x + lengthdir_x(sr, sa), fy - ph * 210 + lengthdir_y(sr * k, sa),
            _x + lengthdir_x(sr * 0.92, sa + 26), fy - ph * 210 - 34 + lengthdir_y(sr * 0.92 * k, sa + 26), 2.5);
    }

    // 叶子
    for (var leaf = 0; leaf < 7; leaf++)
    {
        var lph = frac(_t * 1.1 + leaf * 0.143);
        var la = leaf * 51 + _t * 220;
        var lr = R * (0.8 - lph * 0.4);
        var lx = _x + lengthdir_x(lr, la);
        var ly = fy - lph * 240 + lengthdir_y(lr * k, la);

        draw_set_alpha(_a * sin(lph * pi) * 0.9);
        draw_set_color(wind);
        draw_ellipse(lx - 6, ly - 3, lx + 6, ly + 3, false);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 冰寒·落雨：增幅演出——头顶凝出一圈透视冰环，环上垂挂冰棱，三枚冰枪在上方悬停待发
function fx_frost_guard(_x, _y, _t, _a)
{
    var ice = make_color_rgb(126, 198, 255);
    var ice2 = make_color_rgb(228, 248, 255);
    var deep = make_color_rgb(58, 108, 184);
    var grow = clamp(_t / 0.3, 0, 1);
    var ge = grow * grow * (3 - 2 * grow);
    var hy = max(84, _y - 250);      // 悬在头顶上方，不再套在身上
    var R = 132 * ge;

    if (R < 3) return;

    fx_glow(_x, hy, 130 * ge, ice, _a * 0.18);

    // 冰环：两道水平悬浮的透视椭圆，反向旋转
    for (var fr = 0; fr < 2; fr++)
    {
        var frr = R * (1 - fr * 0.16);
        var frs = _t * (26 + fr * 16) * ((fr mod 2 == 0) ? 1 : -1) + fr * 70;
        var prev_x = 0;
        var prev_y = 0;
        var ring_ok = false;

        for (var fs = 0; fs <= 44; fs++)
        {
            if ((fs + fr * 5) mod 11 >= 9) { ring_ok = false; continue; }

            var fa = frs + fs * (360 / 44);
            var fpx = _x + lengthdir_x(frr, fa);
            var fpy = hy + lengthdir_y(frr * 0.30, fa);

            if (ring_ok)
            {
                draw_set_alpha(_a * (0.34 - fr * 0.10));
                draw_set_color(ice);
                draw_line_width(prev_x, prev_y, fpx, fpy, 3.2 - fr);
                draw_set_alpha(_a * (0.16 - fr * 0.05));
                draw_set_color(ice2);
                draw_line_width(prev_x, prev_y, fpx, fpy, 1.1);
            }

            prev_x = fpx;
            prev_y = fpy;
            ring_ok = true;
        }
    }

    // 环下垂挂的冰棱：远近分两遍，远端更短更暗
    for (var pass = 0; pass < 2; pass++)
    {
        for (var sd = 0; sd < 14; sd++)
        {
            var sa = sd * (360 / 14) + _t * 18;
            var dz = sin(degtorad(sa));
            if ((dz > 0) != (pass == 1)) continue;

            var near = (dz + 1) * 0.5;
            var sx = _x + lengthdir_x(R * 0.98, sa);
            var sy = hy + lengthdir_y(R * 0.30, sa);
            var sh = (18 + (sd mod 3) * 12) * (0.55 + 0.6 * near) * ge;
            var sw = 4.6 * (0.6 + 0.5 * near);

            draw_set_alpha(_a * (0.28 + 0.5 * near));
            draw_set_color((sd mod 2 == 0) ? deep : ice);
            draw_triangle(sx - sw, sy, sx + sw, sy, sx, sy + sh, false);
            draw_set_alpha(_a * (0.35 + 0.45 * near));
            draw_set_color(ice2);
            draw_line_width(sx, sy, sx, sy + sh * 0.92, 1.1);
        }
    }

    // 三枚冰枪悬在光环上方，枪尖指向敌方
    for (var l = 0; l < 3; l++)
    {
        var appear = clamp((_t - 0.14 - l * 0.10) / 0.25, 0, 1);
        if (appear <= 0) continue;

        var pin = 0.6 + l * 0.2;
        var lx = _x - 54 + l * 62;
        var ly = hy - 56 - l * 22 - sin(_t * 7 + l * 1.6) * 4;
        var len = 84 * pin * appear;
        var wid = 7.5 * pin;

        draw_set_alpha(_a * 0.85 * appear);
        draw_set_color(deep);
        draw_triangle(lx, ly - wid, lx, ly + wid, lx + len, ly, false);
        draw_set_alpha(_a * 0.95 * appear);
        draw_set_color(ice2);
        draw_triangle(lx + 2, ly - wid * 0.4, lx + 2, ly + wid * 0.4, lx + len * 0.92, ly, false);
    }

    // 环周围上升的寒气
    for (var m = 0; m < 10; m++)
    {
        var ph = frac(_t * 1.0 + m * 0.173);
        var mx = _x + sin(m * 2.1 + _t * 1.5) * (R * 0.9);
        var my = hy + 26 - ph * 120;

        fx_glow(mx, my, 5 + 3 * sin(ph * pi), ice, _a * sin(ph * pi) * 0.5);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 友谊：两枚倾角不同的金粉光环像陀螺仪一样交扣；前半圈粗而亮，后半圈细而暗，光点近大远小
function fx_friendship_oath(_x, _y, _t, _a)
{
    var pink = make_color_rgb(255, 140, 180);
    var gold = make_color_rgb(255, 206, 120);
    var white = make_color_rgb(255, 240, 245);
    var cy = _y - 60;
    var e = _t * _t * (3 - 2 * _t);
    var R = lerp(150, 112, e);
    var segs = 44;

    fx_glow(_x, cy, 150, pink, _a * 0.2);

    for (var k = 0; k < 2; k++)
    {
        var tilt = (k == 0) ? 28 : -34;
        var spin = _t * (k == 0 ? 150 : -120) + k * 70;
        var col = (k == 0) ? pink : gold;

        for (var s = 0; s < segs; s++)
        {
            var a0 = spin + s * (360 / segs);
            var a1 = a0 + (360 / segs);

            // 环上的点：先在水平面画圆，再按倾角压成椭圆；z 越大离观察者越近
            var x0 = lengthdir_x(R, a0); var z0 = lengthdir_y(R, a0);
            var x1 = lengthdir_x(R, a1); var z1 = lengthdir_y(R, a1);
            var near = (z0 + z1) / (2 * R);

            draw_set_alpha(_a * (0.35 + 0.6 * (near * 0.5 + 0.5)));
            draw_set_color((near > 0.6) ? white : col);
            draw_line_width(_x + x0, cy + z0 * dsin(tilt),
                _x + x1, cy + z1 * dsin(tilt), 2.5 + 4.5 * (near * 0.5 + 0.5));
        }

        // 环上的亮珠：让旋转看得出来
        var bx = _x + lengthdir_x(R, spin);
        var by = cy + lengthdir_y(R, spin) * dsin(tilt);
        fx_glow(bx, by, 22, white, _a * 0.9);
        draw_set_alpha(_a);
        draw_set_color(white);
        draw_circle(bx, by, 5, false);
    }

    // 环心：两枚相依的光核
    fx_glow(_x - 16, cy, 26 + e * 14, pink, _a * 0.8);
    fx_glow(_x + 16, cy, 26 + e * 14, gold, _a * 0.8);
    draw_set_alpha(_a);
    draw_set_color(white);
    draw_circle(_x - 16, cy, 5, false);
    draw_circle(_x + 16, cy, 5, false);

    // 四枚元素光点沿外圈轨道运行，近大远小
    var cols = [make_color_rgb(255, 120, 60), make_color_rgb(110, 230, 150),
        make_color_rgb(110, 190, 255), make_color_rgb(240, 190, 90)];

    for (var i = 0; i < 4; i++)
    {
        var ang = _t * 220 + i * 90;
        var dz = sin(degtorad(ang));
        var px = _x + lengthdir_x(R + 34, ang);
        var py = cy + lengthdir_y((R + 34) * 0.38, ang);
        var sc = 0.8 + 0.4 * dz;

        fx_glow(px, py, 16 * sc, cols[i], _a * 0.9);
        draw_set_alpha(_a);
        draw_set_color(white);
        draw_circle(px, py, 4 * sc, false);
    }

    // 飘散的花瓣光点
    for (var p = 0; p < 12; p++)
    {
        var ph = frac(_t * 0.9 + p * 0.171);
        var pa = p * 53 + _t * 30;
        var pd = 60 + (p mod 4) * 30;

        draw_set_alpha(_a * sin(ph * pi) * 0.8);
        draw_set_color((p mod 2 == 0) ? pink : gold);
        draw_ellipse(_x + lengthdir_x(pd, pa) - 4, cy + 60 - ph * 260 - 2,
            _x + lengthdir_x(pd, pa) + 4, cy + 60 - ph * 260 + 2, false);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 凝聚魔力：四周的魔力光点螺旋汇聚到身前，凝成一颗越转越亮的魔力球
function fx_mana_channel(_x, _y, _t, _a)
{
    var cx = _x + 80;
    var cy = _y - 80;
    var mana = make_color_rgb(110, 150, 255);
    var mana2 = make_color_rgb(190, 215, 255);
    var gather = clamp(_t / 0.7, 0, 1);
    var orb = 10 + gather * 22;

    // 汇聚的光点：沿螺旋线从四周收拢，越靠近越亮
    for (var i = 0; i < 26; i++)
    {
        var ph = frac(_t * 1.25 + i * 0.071);
        var ang = i * 137 + ph * 320;
        var d = lerp(230, orb * 0.6, ph);

        fx_glow(cx + lengthdir_x(d, ang), cy + lengthdir_y(d * 0.7, ang), 6 + ph * 5,
            (i mod 3 == 0) ? mana2 : mana, _a * sin(ph * pi) * 0.85);
    }

    // 魔力球：外晕 + 球体 + 亮芯
    fx_glow(cx, cy, orb * 2.6, mana, _a * 0.5);
    draw_set_alpha(_a * 0.95);
    draw_set_color(make_color_rgb(52, 84, 190));
    draw_circle(cx, cy, orb, false);
    draw_set_color(mana);
    draw_circle(cx - 1, cy - 2, orb * 0.8, false);
    draw_set_color(mana2);
    draw_circle(cx - 2, cy - 4, orb * 0.5, false);
    draw_set_color(c_white);
    draw_circle(cx - 3, cy - 5, orb * 0.22, false);

    // 两道缓慢环绕的魔力环
    for (var ring = 0; ring < 2; ring++)
    {
        var rr = orb + 16 + ring * 14;
        var base = _t * (200 - ring * 90) + ring * 100;

        for (var seg = 0; seg < 20; seg++)
        {
            if ((seg + ring) mod 5 >= 3) continue;

            var a0 = base + seg * 18;
            var a1 = a0 + 18;

            draw_set_alpha(_a * 0.7);
            draw_set_color((seg mod 2 == 0) ? mana2 : mana);
            draw_line_width(cx + lengthdir_x(rr, a0), cy + lengthdir_y(rr * 0.5, a0),
                cx + lengthdir_x(rr, a1), cy + lengthdir_y(rr * 0.5, a1), 2);
        }
    }

    // 凝成时的脉冲
    var done = clamp((_t - 0.7) / 0.3, 0, 1);
    if (done > 0)
    {
        fx_ring(cx, cy, orb + done * 110, (orb + done * 110) * 0.7, mana2, _a * (1 - done), 4);
        fx_sparks(cx, cy, 14, 4.2, done, orb, 170, mana, mana2, _a, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 风墙：宽风带、细流线、白色风丝共用同一弧面。
function fx_su_leaf(_x,_y,_rot,_size,_a)
{
    var vx=cos(_rot)*_size;
    var vy=sin(_rot)*_size;
    var fold=0.13+abs(cos(_rot*1.7))*0.36;
    var lime=make_color_rgb(206,238,125);
    var jade=make_color_rgb(47,153,108);
    draw_set_alpha(_a);
    draw_triangle_color(_x-vx,_y-vy,_x+vx,_y+vy,_x-vy*fold,_y+vx*fold,jade,lime,jade,false);
    draw_triangle_color(_x-vx,_y-vy,_x+vx,_y+vy,_x+vy*fold,_y-vx*fold,lime,jade,lime,false);
    draw_set_color(make_color_rgb(245,255,190));
    draw_line(_x-vx,_y-vy,_x+vx*0.6,_y+vy*0.6);
}

function fx_wind_wall(_x,_y,_rw,_rh,_t,_a)
{
    var mint=make_color_rgb(106,240,190);
    var pale=make_color_rgb(219,255,248);
    var sea=make_color_rgb(43,187,172);
    var grow=1-sqr(1-clamp((_t-0.09)/0.55,0,1));
    var release=clamp((_t-0.65)/0.35,0,1);
    var pressure=sin(release*pi);
    var foot=_y+_rh*0.89;
    if (_t<0.56)
    {
        var p=min(1,_t/0.5);
        for (var i=0;i<4;i++)
        {
            var sy=foot-12*i;
            fx_su_arc(_x-_rw*(1.1-p),sy-44*i*(1-p),_x+_rw*(0.7+p*0.44),sy-p*40,
                16,22+12*i,5-i,mint,_a*(1-p)*0.9);
        }
    }
    // 角度从脚边延伸至头顶，横向投影随曲面经度改变。
    for (var i=0;i<22;i++)
    {
        var band=i<5;
        var thin=i>=12;
        var flow_rate=band ? 0.68 : (thin ? 2.45 : 1.32);
        var phase=i*2.4+_t*flow_rate*4;
        var lane=0.5+0.42*sin(phase);
        var head=frac(i*0.618+_t*flow_rate);
        var span=band ? 0.86 : (thin ? 0.24 : 0.5);
        var lx=0;
        var ly=0;
        for (var j=0;j<=24;j++)
        {
            var q=j/24;
            var u=band ? q : head+(q-0.5)*span;
            var theta=clamp(u,0,1)*pi*grow;
            var bend=sin(theta);
            var rad=_rw*(0.57+lane*0.82+0.1*sin(theta*3+phase))+pressure*21;
            var bx=_x+_rw*0.23+bend*rad+release*release*24;
            var by=_y+cos(theta)*_rh*0.94+(lane-0.5)*27*bend-release*release*65;
            if (j>0 && u>=0 && u<=1)
            {
                var fade=sin(pi*q)*min(1,bend*6);
                draw_set_color(band ? sea : (thin ? pale : mint));
                draw_set_alpha(_a*fade*(band ? 0.16 : (thin ? 0.9 : 0.58))*(1-release*0.72));
                draw_line_width(lx,ly,bx,by,max(0.65,(band ? 21 : (thin ? 1.7 : 5))*sin(pi*q)));
            }
            lx=bx; ly=by;
        }
    }
    for (var i=0;i<3;i++)
    {
        var ang=pi*(0.42+0.18*i)*grow;
        var bx=_x+_rw*(0.23+sin(ang)*(1.05+0.17*cos(_t*9+i*2)))-(1-grow)*_rw;
        var by=_y+cos(ang)*_rh*0.94-41*release;
        fx_su_leaf(bx,by,_t*10+i*2,10+i,_a);
    }
    if (pressure>0)
        fx_su_arc(_x+_rw*0.24,foot,_x+_rw*0.24,_y-_rh*0.94,_rw*1.45+release*31,0,3,pale,_a*pressure*0.75);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 熔岩加护：裂隙位于地面层；岩片按身体左右分布，不沿共鸣轨道旋转。
function fx_su_ward_floor(_x,_y,_rw,_age)
{
    var p=clamp(_age/17,0,1);
    var heat=0.23+0.66*max(0,1-_age/46)+0.07*sin(_age*0.09);
    for (var i=0;i<7;i++)
    {
        var lx=_x;
        var ly=_y;
        for (var j=1;j<=4;j++)
        {
            var ang=i*2.4+0.19*sin(i+j*4);
            var bx=_x+cos(ang)*_rw*j*0.3*p;
            var by=_y+sin(ang)*j*5*p;
            draw_set_alpha(heat*p);
            draw_set_color(make_color_rgb(83,38,30));
            draw_line_width(lx,ly,bx,by,6-j);
            draw_set_color(make_color_rgb(255,113,35));
            draw_line_width(lx,ly,bx,by,2.5-j*0.45);
            lx=bx; ly=by;
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function fx_su_basalt(_x,_y,_r,_rot,_heat,_a)
{
    var black=make_color_rgb(36,28,33);
    var ash=make_color_rgb(97,77,70);
    var ember=merge_color(make_color_rgb(79,43,36),make_color_rgb(255,79,14),_heat);
    var hot=merge_color(ember,make_color_rgb(255,224,105),_heat);
    var vx=cos(_rot)*_r;
    var vy=sin(_rot)*_r;
    fx_glow(_x,_y,_r*1.75,ember,_a*_heat*0.26);
    draw_set_alpha(_a);
    for (var j=0;j<7;j++)
    {
        var ang=j*pi*2/7;
        var next_ang=(j+1)*pi*2/7;
        var r0=1+0.15*sin(j*4+_rot);
        var r1=1+0.15*sin(((j+1) mod 7)*4+_rot);
        var ax=_x+(vx*cos(ang)*0.68-vy*sin(ang))*r0;
        var ay=_y+(vy*cos(ang)*0.68+vx*sin(ang))*r0;
        var bx=_x+(vx*cos(next_ang)*0.68-vy*sin(next_ang))*r1;
        var by=_y+(vy*cos(next_ang)*0.68+vx*sin(next_ang))*r1;
        var face=merge_color(black,ash,0.45+0.42*cos(ang+1.4));
        draw_triangle_color(ax,ay,bx,by,_x,_y,face,face,black,false);
        draw_set_color(j>=4 ? ash : black);
        draw_line_width(ax,ay,bx,by,1.5);
    }
    for (var j=0;j<3;j++)
    {
        var ang=j*2.1+0.6;
        var bx=_x+vx*0.57*cos(ang)-vy*0.84*sin(ang);
        var by=_y+vy*0.57*cos(ang)+vx*0.84*sin(ang);
        var mx=lerp(_x,bx,0.53)+vx*0.15;
        var my=lerp(_y,by,0.53)+vy*0.15;
        draw_set_color(ember);
        draw_line_width(_x,_y,mx,my,3.6);
        draw_line_width(mx,my,bx,by,2.3);
        draw_set_color(hot);
        draw_line_width(_x,_y,mx,my,1.3);
        draw_line(mx,my,bx,by);
    }
}

// mode 0 升起，1 持续，2 冷却。
function fx_su_ward(_x,_y,_rw,_rh,_t,_a,_hit,_mode)
{
    if (_a<=0) return;
    var cast_p=_mode==0;
    var end_p=_mode==2 ? _t : 0;
    var pulse=sin(pi*_hit);
    var lock_p=cast_p ? sin(pi*clamp((_t-0.55)/0.35,0,1)) : 0;
    for (var i=0;i<(cast_p ? 6 : 4);i++)
    {
        var side=i mod 2==0 ? -1 : 1;
        var row=floor(i/2);
        var phase=i*2.4+_t*3.5;
        var lift=cast_p ? 1-sqr(1-clamp((_t-0.08-row*0.05)/0.46,0,1)) : 1;
        var heat=cast_p ? min(1,lift*0.8+lock_p) : min(1,0.57+0.17*sin(phase)+pulse);
        var radius_f=cast_p ? lerp(29,13,clamp((_t-0.7)/0.3,0,1)) : 13;
        var bx=_x+side*(_rw*(0.86+0.12*sin(i*3.7))-lock_p*15-pulse*11+sin(_hit*24)*pulse*4);
        var by=lerp(_y+_rh*0.92,_y+_rh*(-0.36+row*0.54)+sin(phase)*5,lift);
        by=lerp(by,_y+_rh*0.93,sqr(end_p));
        var opacity=_a*lift*(cast_p && row==2 ? 1-_t*_t : 1);
        if (_mode==1) opacity*=0.82+0.18*pulse;
        fx_su_basalt(bx,by,radius_f*(1-end_p),side*(0.24+0.12*sin(phase)),heat*(1-end_p),opacity);
        for (var k=0;k<(cast_p ? 5 : 2);k++)
        {
            var q=frac(_t*1.45+i*0.37+k*0.61);
            var sx=bx+sin(k*17+phase)*(10+q*18);
            if (_mode==2)
                fx_shard3d(sx,by+q*17,6,3,k*61+end_p*250,make_color_rgb(75,59,51),c_black,c_gray,opacity);
            else
            {
                draw_set_alpha(opacity*sin(pi*q)*heat);
                draw_set_color(make_color_rgb(255,160,53));
                draw_circle(sx,by-q*42,1.6+lock_p,false);
            }
        }
    }
    draw_set_color(c_white);
    draw_set_alpha(1);
}

function fx_su_guard_trail(_v,_dx,_dy)
{
    var p=_v.age/_v.life;
    var fade=min(1,(1-p)*4);
    if (_v.kind=="cool")
        fx_su_ward(_v.sx,_v.sy,_v.rw,_v.rh,p,fade,0,2);
    else if (_v.kind=="leaf")
    {
        for (var i=0;i<3;i++)
        {
            var ang=pi*(0.42+0.18*i);
            var sx=_v.sx+_v.rw*(0.23+sin(ang)*(1.05+0.17*cos(9+i*2)));
            var sy=_v.sy+cos(ang)*_v.rh*0.94-41;
            var bx=sx+sin(p*14+i)*30*sin(pi*p)+p*(40-i*33);
            var by=lerp(sy,_v.sy+_v.rh*0.96,min(1,p*1.25))+sin(p*21+i)*9*sin(pi*p);
            if (p<0.35) fx_su_arc(bx,by,bx-52,by+26,0,9,1.4,make_color_rgb(173,245,218),0.58*(1-p/0.35));
            fx_su_leaf(bx,by,10+i*2+min(p,0.8)*11,10+i,fade);
        }
    }
    else
    {
        var orange=make_color_rgb(255,105,22);
        var hot=make_color_rgb(255,238,133);
        var sx=_v.sx+_v.rw;
        var sy=_v.sy-24;
        var q=clamp((p-0.19)/0.64,0,1);
        var arc=48+sin(_v.phase)*35;
        if (p<0.23)
        for (var i=0;i<4;i++)
        {
            var join_p=min(1,p/0.19);
            var bx=lerp(_v.sx+(i mod 2==0 ? -1 : 1)*_v.rw,sx,join_p);
            var by=lerp(_v.sy-50+floor(i/2)*88,sy,join_p);
            fx_glow(bx,by,9,orange,0.8);
            draw_set_color(hot);
            draw_circle(bx,by,3,false);
        }
        if (q<1)
        {
            for (var i=8;i>=0;i--)
            {
                var u=max(0,q-i*0.014);
                var bx=lerp(sx,_dx,u);
                var by=lerp(sy,_dy,u)-sin(pi*u)*arc;
                draw_set_alpha((1-i/9)*min(1,p*6));
                draw_circle_color(bx,by,10-i,hot,orange,false);
            }
            fx_glow(bx,by,21,orange,0.6);
        }
        else
        {
            fx_glow(_dx,_dy,59,orange,fade*0.6);
            draw_set_alpha(fade);
            draw_set_color(hot);
            draw_roundrect(_dx-45,_dy-59,_dx+45,_dy+59,true);
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 霜碎：一柄巨型冰枪从高空坠向目标，命中后炸开冰环与漫天冰片
function fx_frost_shatter(_sx, _sy, _tx, _ty, _t, _a)
{
    var ice = make_color_rgb(110, 190, 255);
    var ice2 = make_color_rgb(220, 245, 255);
    var ice_dark = make_color_rgb(40, 96, 170);
    var ang = point_direction(_sx, _sy, _tx, _ty);

    if (_t < 0.52)
    {
        // 枪身：沿飞行方向的一柄长冰枪，枪尖在前
        var fall = clamp(_t / 0.5, 0, 1);
        var e = fall * fall;
        var hx = lerp(_sx, _tx, e);
        var hy = lerp(_sy, _ty, e);
        var len = 300;
        var wid = 44;

        var tip_x = hx + lengthdir_x(len * 0.5, ang);
        var tip_y = hy + lengthdir_y(len * 0.5, ang);
        var tail_x = hx - lengthdir_x(len * 0.5, ang);
        var tail_y = hy - lengthdir_y(len * 0.5, ang);
        var mid_x = hx + lengthdir_x(len * 0.18, ang);
        var mid_y = hy + lengthdir_y(len * 0.18, ang);

        // 拖尾光带
        draw_set_alpha(_a * 0.25);
        draw_set_color(ice);
        draw_line_width(tail_x - lengthdir_x(160, ang), tail_y - lengthdir_y(160, ang), tip_x, tip_y, 46);

        // 枪身：暗面 + 亮面 + 枪尖
        draw_set_alpha(_a);
        draw_set_color(ice_dark);
        draw_triangle(tail_x, tail_y, mid_x + lengthdir_x(wid, ang + 90), mid_y + lengthdir_y(wid, ang + 90),
            tip_x, tip_y, false);
        draw_set_color(ice);
        draw_triangle(tail_x, tail_y, mid_x + lengthdir_x(wid, ang - 90), mid_y + lengthdir_y(wid, ang - 90),
            tip_x, tip_y, false);
        draw_set_color(ice2);
        draw_line_width(tail_x, tail_y, tip_x, tip_y, 4);

        // 枪身两侧的冰棱
        for (var f = 0; f < 5; f++)
        {
            var fu = 0.12 + f * 0.16;
            var fx0 = lerp(tail_x, tip_x, fu);
            var fy0 = lerp(tail_y, tip_y, fu);
            var side = (f mod 2 == 0) ? 1 : -1;

            draw_set_alpha(_a * 0.85);
            draw_set_color(ice2);
            draw_triangle(fx0, fy0,
                fx0 - lengthdir_x(40, ang) + lengthdir_x(14, ang + 90 * side),
                fy0 - lengthdir_y(40, ang) + lengthdir_y(14, ang + 90 * side),
                fx0 + lengthdir_x(18, ang + 90 * side), fy0 + lengthdir_y(18, ang + 90 * side), false);
        }
    }

    // 命中：冰环、地面冰纹、飞散的冰片和瞬间白闪
    var hit = clamp((_t - 0.5) / 0.5, 0, 1);
    if (hit > 0)
    {
        var hb = 1 - sqr(1 - hit);
        var fade = 1 - hit * 0.8;

        fx_glow(_tx, _ty, 150 + hb * 220, ice, _a * fade * 0.5);
        fx_ring(_tx, _ty, 40 + hb * 380, (40 + hb * 380) * 0.42, ice2, _a * (1 - hit), 5);
        fx_ring(_tx, _ty, 20 + hb * 230, (20 + hb * 230) * 0.42, ice, _a * (1 - hit) * 0.8, 3);

        for (var c = 0; c < 12; c++)
        {
            var ca = c * 30 + 11;
            var cr = 40 + hb * (200 + (c mod 3) * 50);
            var bend = (c mod 2 == 0) ? 9 : -9;

            draw_set_alpha(_a * 0.7 * fade);
            draw_set_color(ice);
            draw_line_width(_tx + lengthdir_x(18, ca), _ty + lengthdir_y(8, ca),
                _tx + lengthdir_x(cr, ca + bend), _ty + lengthdir_y(cr * 0.42, ca + bend), 3);
        }

        for (var s = 0; s < 30; s++)
        {
            var sa = s * 12 + sin(s * 1.7) * 14;
            var spd = 0.5 + 0.5 * abs(sin(s * 2.3));
            var sd = 60 + hb * 420 * spd;
            var px = _tx + lengthdir_x(sd, sa);
            var py = _ty + lengthdir_y(sd * 0.5, sa) - sin(hit * pi) * (120 + (s mod 5) * 40) * spd;
            var sz = 10 + (s mod 4) * 6;
            var rot = sa + hit * 400 * ((s mod 2 == 0) ? 1 : -1);

            draw_set_alpha(_a * (1 - hit * 0.9));
            draw_set_color((s mod 3 == 0) ? ice2 : ice);
            draw_triangle(px + lengthdir_x(sz, rot), py + lengthdir_y(sz, rot),
                px + lengthdir_x(sz * 0.5, rot + 120), py + lengthdir_y(sz * 0.5, rot + 120),
                px + lengthdir_x(sz * 0.7, rot + 240), py + lengthdir_y(sz * 0.7, rot + 240), false);
        }

        if (hit < 0.18)
        {
            draw_set_alpha(_a * (1 - hit / 0.18) * 0.5);
            draw_set_color(c_white);
            draw_circle(_tx, _ty, 120 + hit * 500, false);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 狂风·流羽：数枚羽毛状风刃在苏灵兮周围的空气里飘荡，分前后两层以便被身体遮挡
// _front 为 true 时只画身前的一半，false 时只画身后的一半
function fx_wind_feathers(_x, _y, _time, _front, _a)
{
    var fc1 = make_color_rgb(96, 206, 238);
    var fc2 = make_color_rgb(180, 240, 250);
    var fc3 = make_color_rgb(238, 254, 255);

    for (var wf = 0; wf < 9; wf++)
    {
        var wf_a = _time * (20 + (wf mod 4) * 6) * ((wf mod 2 == 0) ? 1 : -1) + wf * 41;
        var wf_dz = sin(degtorad(wf_a));
        if ((wf_dz > 0) != _front) continue;

        var wf_near = 0.5 + 0.5 * wf_dz;
        var wf_r = 150 + (wf mod 3) * 40;
        var wf_hgt = -104 + (wf mod 5) * 48 + sin(_time * 1.3 + wf * 1.7) * 8;
        var wf_x = _x + lengthdir_x(wf_r, wf_a);
        var wf_y = _y + 4 + wf_hgt + lengthdir_y(wf_r * 0.26, wf_a) * 0.7;
        var wf_s = 0.68 + 0.5 * wf_near;
        var wf_ang = 236 + sin(_time * 1.6 + wf * 2.1) * 34;
        var wf_len = 34 * wf_s;
        var wf_dim = _front ? 1 : 0.5;

        var wf_tx = wf_x + lengthdir_x(wf_len, wf_ang);
        var wf_ty = wf_y + lengthdir_y(wf_len, wf_ang);
        var wf_mx = wf_x + lengthdir_x(wf_len * 0.45, wf_ang + 6);
        var wf_my = wf_y + lengthdir_y(wf_len * 0.45, wf_ang + 6);

        // 羽片本体：柔光 + 羽面 + 羽轴
        draw_set_alpha(_a * 0.20 * wf_dim);
        draw_set_color(fc1);
        draw_line_width(wf_x, wf_y, wf_tx, wf_ty, 15 * wf_s);
        draw_set_alpha(_a * 0.72 * wf_dim);
        draw_set_color(fc1);
        draw_line_width(wf_mx, wf_my, wf_tx, wf_ty, 5.2 * wf_s);
        draw_set_alpha(_a * 0.9 * wf_dim);
        draw_set_color(fc3);
        draw_line_width(wf_x, wf_y, wf_tx, wf_ty, 1.3 * wf_s);

        // 两侧羽枝：不对称，尖端略收
        for (var wb = 0; wb < 4; wb++)
        {
            var wb_u = 0.26 + wb * 0.19;
            var wb_bx = lerp(wf_x, wf_tx, wb_u);
            var wb_by = lerp(wf_y, wf_ty, wb_u);
            var wb_side = (wb mod 2 == 0) ? -1 : 1;
            var wb_len = (9 - wb * 1.1) * wf_s;

            draw_set_alpha(_a * 0.6 * wf_dim);
            draw_set_color(fc2);
            draw_line_width(wb_bx, wb_by,
                wb_bx + lengthdir_x(wb_len, wf_ang + wb_side * 52),
                wb_by + lengthdir_y(wb_len, wf_ang + wb_side * 52), 2.1 * wf_s);
        }

        // 羽尖的细风丝，表现羽毛被气流托着
        draw_set_alpha(_a * 0.4 * wf_dim);
        draw_set_color(fc2);
        draw_line_width(wf_tx, wf_ty,
            wf_tx + lengthdir_x(12 * wf_s, wf_ang + 18),
            wf_ty + lengthdir_y(12 * wf_s, wf_ang + 18), 1.1);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 女巫吟唱：角色周围不断随机浮现符文，停留片刻后消散（不带钟表、不铺地面法阵）
function fx_witch_runes(_x, _y, _time, _pulse, _a)
{
    var rune = make_color_rgb(196, 138, 250);
    var rune2 = make_color_rgb(246, 230, 255);

    fx_glow(_x, _y - 30, 120, rune, _a * (0.04 + _pulse * 0.08));

    var slots = 12;
    for (var i = 0; i < slots; i++)
    {
        // 每个槽位周期不同；随机感来自整数哈希，所以每轮位置固定、不会逐帧乱跳
        var cycle = (1.5 + ((i * 37) mod 9) * 0.12) * 2;
        var slot_t = _time / cycle + i * 0.618;
        var round_n = floor(slot_t);
        var ph = frac(slot_t);

        if (ph > 0.62) continue;

        var appear = sin(ph / 0.62 * pi);
        var h1 = frac(abs(sin((round_n + i * 7.13) * 12.9898)) * 43758.5453);
        var h2 = frac(abs(sin((round_n * 3.7 + i * 19.7) * 78.233)) * 24634.6345);
        var h3 = frac(abs(sin((round_n * 5.1 + i * 41.3) * 39.425)) * 56445.2341);

        var ang = -150 + h1 * 300;
        var rad = (108 + h2 * 88) * 3;
        var rx = _x + lengthdir_x(rad, ang);
        var ry = _y - 20 + lengthdir_y(rad * 0.40, ang) - h3 * 26;
        var sc = 0.7 + h3 * 0.5;

        // 符文外的柔光
        draw_set_alpha(_a * appear * 0.28);
        draw_set_color(rune);
        draw_circle(rx, ry, 11 * sc, false);

        draw_set_alpha(_a * appear * 0.92);
        draw_set_color(rune2);

        // 四种符文笔画，按哈希决定，避免每次都是同一个符号
        var glyph = floor(h1 * 4);
        if (glyph == 0)
        {
            draw_line_width(rx - 7 * sc, ry + 7 * sc, rx, ry - 8 * sc, 1.6);
            draw_line_width(rx, ry - 8 * sc, rx + 7 * sc, ry + 7 * sc, 1.6);
            draw_line_width(rx - 3 * sc, ry, rx + 3 * sc, ry, 1.2);
        }
        else if (glyph == 1)
        {
            draw_line_width(rx, ry - 8 * sc, rx, ry + 8 * sc, 1.6);
            draw_line_width(rx - 6 * sc, ry - 4 * sc, rx + 6 * sc, ry - 4 * sc, 1.2);
            draw_line_width(rx - 4 * sc, ry + 7 * sc, rx + 4 * sc, ry + 7 * sc, 1.2);
        }
        else if (glyph == 2)
        {
            draw_line_width(rx - 7 * sc, ry - 6 * sc, rx + 6 * sc, ry + 6 * sc, 1.6);
            draw_line_width(rx + 6 * sc, ry - 6 * sc, rx - 7 * sc, ry + 6 * sc, 1.6);
            draw_circle(rx, ry, 2.2 * sc, true);
        }
        else
        {
            draw_circle(rx, ry, 6 * sc, true);
            draw_line_width(rx, ry - 9 * sc, rx, ry + 9 * sc, 1.2);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 尘（星星的孩子）卡牌演出
// ============================================================

// 彗星：起势（头顶汇聚）→ 展开（彗核拉出尾迹）→ 高潮（划弧坠落，逼近时变大、地面投影变实）
//       → 命中（焦痕与冲击环）→ 余韵（冷却的焦痕与上升余烬）
function fx_chen_comet(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(104, 188, 255);
    var deep = make_color_rgb(54, 100, 196);
    var pale = make_color_rgb(234, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var gy = min(_ty + 150, room_height - 330);

    var gather = clamp(_t / 0.18, 0, 1);        // 起势
    var fly = clamp((_t - 0.18) / 0.42, 0, 1);  // 展开 + 高潮
    var fly_e = fly * fly;
    var hit_at = chen_hit_time("chen_comet");   // 与粒子触发共用同一个命中时刻
    var hit = clamp((_t - hit_at) / (1 - hit_at), 0, 1);  // 命中 + 余韵
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var ox = _sx + 60;
    var oy = _sy - 300;
    var cx = (_sx + _tx) * 0.5 + 40;
    var cy = min(oy, _ty) - 260;
    var ex = _tx;
    var ey = _ty - 10;

    // ---- 起势：环境压暗，让后面的高潮更亮 ----
    if (gather < 1) fx_stage_dim(ox, oy, 150, live * (1 - gather) * 0.8);

    // ---- 彗核位置（贝塞尔弧线）与逼近程度 ----
    var hx = lerp(lerp(ox, cx, fly_e), lerp(cx, ex, fly_e), fly_e);
    var hy = lerp(lerp(oy, cy, fly_e), lerp(cy, ey, fly_e), fly_e);
    var height = max(0, gy - hy);
    var near = clamp(1 - height / 520, 0, 1);
    var head_k = 0.7 + 0.6 * near;

    // ---- 地面投影：越近越实 ----
    if (fly > 0 && hit < 0.2)
        fx_ground_shadow(hx, gy, 46 * head_k, 13 * head_k, live * (0.35 + 0.65 * near), height);

    gpu_set_blendmode(1);

    // ---- 起势：收缩环 + 汇聚光点 ----
    if (gather < 1 || fly <= 0)
    {
        for (var gr = 0; gr < 3; gr++)
        {
            var gp = frac(gather * 1.7 + gr * 0.33);
            draw_set_alpha(live * 0.5 * (1 - gp) * gather);
            draw_set_color(blue);
            draw_circle(ox, oy, 110 * (1 - gp) + 8, true);
        }
        for (var gm = 0; gm < 12; gm++)
        {
            var ga = gm * 30 + gather * 240;
            var gd = 120 * (1 - gather);
            draw_set_alpha(live * 0.85 * gather);
            draw_set_color((gm mod 3 == 0) ? gold : pale);
            draw_circle(ox + lengthdir_x(gd, ga), oy + lengthdir_y(gd, ga), 2.2, false);
        }
    }

    // ---- 尾迹：三层渐细 + 分叉尾梢 ----
    if (fly > 0 && hit < 0.5)
    {
        var tail_len = 16;
        var prev_x = hx;
        var prev_y = hy;
        for (var s = 1; s <= tail_len; s++)
        {
            var tu = clamp(fly_e - s * 0.028, 0, 1);
            var k = 1 - s / tail_len;
            var tx2 = lerp(lerp(ox, cx, tu), lerp(cx, ex, tu), tu);
            var ty2 = lerp(lerp(oy, cy, tu), lerp(cy, ey, tu), tu);
            var w = (6 + 22 * k) * head_k * k;

            draw_set_alpha(live * 0.14 * k);
            draw_set_color(deep);
            draw_line_width(prev_x, prev_y, tx2, ty2, w * 2.4);
            draw_set_alpha(live * 0.4 * k);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, tx2, ty2, w * 1.2);
            draw_set_alpha(live * 0.8 * k);
            draw_set_color(gold);
            draw_line_width(prev_x, prev_y, tx2, ty2, w * 0.45);

            prev_x = tx2;
            prev_y = ty2;
        }

        // 分叉尾梢
        var back_dir = point_direction(hx, hy, prev_x, prev_y);
        for (var f = 0; f < 2; f++)
        {
            var fdir = back_dir + ((f == 0) ? -18 : 18);
            var fl2 = 90 * head_k;
            draw_set_alpha(live * 0.4);
            draw_set_color(blue);
            draw_line_width(hx, hy, hx + lengthdir_x(fl2, fdir), hy + lengthdir_y(fl2, fdir), 5);
        }
    }

    // ---- 彗核：菱形弧边星 ----
    if (fly > 0 || gather >= 1)
    {
        fx_star_shape(hx, hy, 22 * head_k, _t * 300, gold, live * 0.95);
        fx_star_shape(hx, hy, 11 * head_k, _t * 300, gold2, live);
    }

    // ---- 命中：焦痕与闪光 ----
    if (hit > 0)
    {
        var hl = 1 - hit;
        draw_set_alpha(live * hl * 0.45);
        draw_set_color(deep);
        draw_ellipse(_tx - 130, gy - 32, _tx + 130, gy + 38, false);
        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(_tx, _ty - 10, 56 * hl + 8, false);
    }

    gpu_set_blendmode(0);

    if (hit > 0)
    {
        fx_ring(_tx, gy, 50 + hit * 160, (50 + hit * 160) * 0.28, blue, live * (1 - hit) * 0.8, 3);
        fx_rays(_tx, _ty - 10, 10, 12, 50 + hit * 100, _t * 160, pale, live * (1 - hit) * 0.85, 2.4);
        fx_sparks(_tx, _ty - 10, 18, 2.5, hit, 18, 150, blue, pale, live, 3.4);

        // 余韵：缓慢上升的余烬
        fx_afterglow_embers(_tx, gy, _t, 16, 220, gold, live * (1 - hit * 0.5));
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星屑散弹：十几颗十字星屑自掌心呈扇形散开，各自划弧飞向目标
function fx_chen_scatter(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var pale = make_color_rgb(232, 248, 255);
    var gold = make_color_rgb(255, 220, 150);

    var ox = _sx + 26;
    var oy = _sy - 96;

    // 出手瞬间的掌心闪光
    var hand = clamp(_t / 0.16, 0, 1);
    if (_t < 0.3)
    {
        gpu_set_blendmode(1);
        for (var hr = 0; hr < 6; hr++)
        {
            var ha = hr * 60 + _t * 300;
            draw_set_alpha(_a * (1 - hand) * 0.6);
            draw_set_color(pale);
            draw_line_width(ox, oy, ox + lengthdir_x(30 * hand, ha), oy + lengthdir_y(30 * hand, ha), 2);
        }
        gpu_set_blendmode(0);
        fx_glow(ox, oy, 34 * hand, pale, _a * (1 - hand) * 0.8);
    }

    // 12 颗星屑：各自延迟出发，沿各自的弧线飞向目标
    for (var i = 0; i < 12; i++)
    {
        var delay = 0.05 + i * 0.022;
        var u = clamp((_t - delay) / 0.42, 0, 1);
        if (u <= 0) continue;

        var ue = u * u * (3 - 2 * u);
        var spread = (i - 5.5) * 15;
        var cx = (ox + _tx) * 0.5 + spread;
        var cy = min(oy, _ty) - 70 - abs(spread) * 0.5;

        if (u < 1)
        {
            var px = lerp(lerp(ox, cx, ue), lerp(cx, _tx, ue), ue);
            var py = lerp(lerp(oy, cy, ue), lerp(cy, _ty - 10, ue), ue);
            var life = 1 - clamp((u - 0.85) / 0.15, 0, 1);
            var size = 2.2 + (i mod 3) * 0.9;
            var sa = _t * 600 + i * 37;

            var u2 = clamp(ue - 0.09, 0, 1);
            var tx2 = lerp(lerp(ox, cx, u2), lerp(cx, _tx, u2), u2);
            var ty2 = lerp(lerp(oy, cy, u2), lerp(cy, _ty - 10, u2), u2);

            gpu_set_blendmode(1);
            // 短拖尾
            draw_set_alpha(_a * 0.35 * life);
            draw_set_color(blue);
            draw_line_width(px, py, tx2, ty2, 2.2);
            // 柔光
            draw_set_alpha(_a * 0.5 * life);
            draw_set_color(blue);
            draw_circle(px, py, size * 2.6, false);
            // 十字星
            draw_set_alpha(_a * 0.95 * life);
            draw_set_color((i mod 4 == 0) ? gold : pale);
            draw_line_width(px - lengthdir_x(size * 3.2, sa), py - lengthdir_y(size * 3.2, sa),
                px + lengthdir_x(size * 3.2, sa), py + lengthdir_y(size * 3.2, sa), 1.4);
            draw_line_width(px - lengthdir_x(size * 3.2, sa + 90), py - lengthdir_y(size * 3.2, sa + 90),
                px + lengthdir_x(size * 3.2, sa + 90), py + lengthdir_y(size * 3.2, sa + 90), 1.4);
            draw_circle(px, py, size * 0.7, false);
            gpu_set_blendmode(0);
        }
        else
        {
            // 命中：小星芒
            var bp = clamp((_t - delay - 0.42) / 0.2, 0, 1);
            if (bp < 1)
            {
                gpu_set_blendmode(1);
                draw_set_alpha(_a * (1 - bp) * 0.7);
                draw_set_color(pale);
                draw_circle(_tx, _ty - 10, 6 + bp * 16, true);
                for (var br = 0; br < 4; br++)
                {
                    var ba = br * 90 + i * 23;
                    draw_line_width(_tx + lengthdir_x(4, ba), _ty - 10 + lengthdir_y(4, ba),
                        _tx + lengthdir_x(12 + bp * 14, ba), _ty - 10 + lengthdir_y(12 + bp * 14, ba), 1.4);
                }
                gpu_set_blendmode(0);
            }
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星感：脚下星图逐层点亮，三星沿弧线升入胸口
function fx_chen_star_sense(_x, _y, _t, _a)
{
    var blue = make_color_rgb(104, 184, 255);
    var pale = make_color_rgb(230, 246, 255);
    var gold = make_color_rgb(255, 220, 150);
    var gy = min(_y + 150, room_height - 330);
    var open = clamp(_t / 0.25, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var rot = _t * 50;

    // 地面星图：两层透视环
    fx_ring(_x, gy, 120 * open, 120 * open * 0.30, blue, live * 0.7, 3);
    fx_ring(_x, gy, 84 * open, 84 * open * 0.30, pale, live * 0.45, 2);

    gpu_set_blendmode(1);

    // 外圈刻度
    for (var tk = 0; tk < 24; tk++)
    {
        var ta = rot * 0.6 + tk * 15;
        var tr0 = (tk mod 4 == 0) ? 0.80 : 0.90;
        draw_set_alpha(live * 0.55 * open);
        draw_set_color((tk mod 4 == 0) ? pale : blue);
        draw_line_width(_x + lengthdir_x(120 * tr0, ta), gy + lengthdir_y(120 * tr0 * 0.30, ta),
            _x + lengthdir_x(120, ta), gy + lengthdir_y(120 * 0.30, ta), 1.8);
    }

    // 黄道十二宫的真实星位（压扁成地面透视），随时间依次点亮
    var zc = fx_star_project("zodiac", _x, gy, 150 * open);
    for (var zk = 0; zk < zc.count; zk++) zc.y[zk] = gy + (zc.y[zk] - gy) * 0.30;
    fx_star_draw_chart(zc, _t * 8, live * 0.9, blue, pale, gold, 1.6, 3.0, clamp((_t - 0.1) / 0.4, 0, 1));

    // 上浮光屑
    for (var m = 0; m < 10; m++)
    {
        var mp = frac(_t * 1.6 + m * 0.137);
        var ma = m * 36 + _t * 60;
        draw_set_alpha(live * sin(mp * pi) * 0.7);
        draw_set_color((m mod 3 == 0) ? gold : pale);
        draw_circle(_x + lengthdir_x(30 + m * 5, ma), _y - 60 - mp * 110, 1.5 + (m mod 2), false);
    }

    // 三颗星沿弧线升到胸口
    for (var s = 0; s < 3; s++)
    {
        var su = clamp((_t - 0.3 - s * 0.14) / 0.34, 0, 1);
        if (su <= 0) continue;

        var sue = su * su * (3 - 2 * su);
        var start_a = 150 + s * 120;
        var sx0 = _x + lengthdir_x(70, start_a);
        var sy0 = gy + lengthdir_y(70 * 0.30, start_a);
        var cx = _x + lengthdir_x(46, start_a + 90);
        var cy = _y - 40;

        if (su < 1)
        {
            var px = lerp(lerp(sx0, cx, sue), lerp(cx, _x, sue), sue);
            var py = lerp(lerp(sy0, cy, sue), lerp(cy, _y - 70, sue), sue);
            var tu = clamp(sue - 0.12, 0, 1);
            var tpx = lerp(lerp(sx0, cx, tu), lerp(cx, _x, tu), tu);
            var tpy = lerp(lerp(sy0, cy, tu), lerp(cy, _y - 70, tu), tu);

            draw_set_alpha(live * 0.4);
            draw_set_color(blue);
            draw_line_width(px, py, tpx, tpy, 2.4);
            draw_set_alpha(live * 0.9);
            draw_set_color(c_white);
            draw_circle(px, py, 3, false);
        }
        else
        {
            // 入体闪光
            var ip = clamp((_t - 0.64 - s * 0.14) / 0.2, 0, 1);
            if (ip < 1)
            {
                for (var ir = 0; ir < 6; ir++)
                {
                    var ia = ir * 60 + _t * 200;
                    draw_set_alpha(live * (1 - ip) * 0.7);
                    draw_set_color(pale);
                    draw_line_width(_x + lengthdir_x(10, ia), _y - 70 + lengthdir_y(10, ia),
                        _x + lengthdir_x(26 + ip * 26, ia), _y - 70 + lengthdir_y(26 + ip * 26, ia), 1.6);
                }
            }
        }
    }

    gpu_set_blendmode(0);

    // 胸口余辉
    fx_glow(_x, _y - 70, 44 + _t * 30, blue, live * 0.35);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星印：星形印记在目标头顶凝成、压下并烙在脚下
function fx_chen_star_seal(_x, _y, _t, _a)
{
    var violet = make_color_rgb(150, 132, 255);
    var deep = make_color_rgb(62, 60, 150);
    var pale = make_color_rgb(232, 228, 255);
    var gy = min(_y + 150, room_height - 330);

    var form = clamp(_t / 0.35, 0, 1);
    var hit_at = chen_hit_time("chen_star_seal");
    var drop = clamp((_t - 0.35) / max(hit_at - 0.35, 0.01), 0, 1);
    var drop_e = drop * drop;
    var stamp = clamp((_t - 0.65) / 0.35, 0, 1);

    var seal_y = lerp(_y - 190, _y - 84, drop_e);
    var seal_r = 46 * (0.4 + 0.6 * form);
    var seal_rot = _t * 90;

    // ---- 印记本体：外环 + 刻度 + 八角星 ----
    gpu_set_blendmode(1);
    draw_set_color(violet);
    draw_set_alpha(_a * 0.75 * form);
    draw_circle(_x, seal_y, seal_r, true);
    draw_circle(_x, seal_y, seal_r - 2, true);
    draw_set_alpha(_a * 0.4 * form);
    draw_set_color(pale);
    draw_circle(_x, seal_y, seal_r * 0.72, true);

    for (var tk = 0; tk < 16; tk++)
    {
        var ta = seal_rot * 0.5 + tk * 22.5;
        var tr = (tk mod 4 == 0) ? 0.80 : 0.90;
        draw_set_alpha(_a * 0.6 * form);
        draw_set_color(pale);
        draw_line_width(_x + lengthdir_x(seal_r * tr, ta), seal_y + lengthdir_y(seal_r * tr, ta),
            _x + lengthdir_x(seal_r, ta), seal_y + lengthdir_y(seal_r, ta), 1.6);
    }

    // 八角星：两个反向四边形
    for (var sq = 0; sq < 2; sq++)
    {
        var base = seal_rot * (sq == 0 ? 1 : -1) + sq * 45;
        for (var e = 0; e < 4; e++)
        {
            var a0 = base + e * 90;
            var a1 = base + (e + 1) * 90;
            draw_set_alpha(_a * 0.7 * form);
            draw_set_color((sq == 0) ? pale : violet);
            draw_line_width(_x + lengthdir_x(seal_r * 0.66, a0), seal_y + lengthdir_y(seal_r * 0.66, a0),
                _x + lengthdir_x(seal_r * 0.66, a1), seal_y + lengthdir_y(seal_r * 0.66, a1), 1.8);
        }
    }

    draw_set_alpha(_a * 0.9 * form);
    draw_set_color(pale);
    draw_circle(_x, seal_y, 4, false);

    // ---- 下压时的光丝 ----
    if (drop > 0 && stamp <= 0)
    {
        for (var th = 0; th < 6; th++)
        {
            var ta2 = th * 60 + 30;
            var tx0 = _x + lengthdir_x(seal_r * 0.7, ta2);
            draw_set_alpha(_a * 0.35 * (1 - drop_e * 0.6));
            draw_set_color(violet);
            draw_line_width(tx0, seal_y, tx0, seal_y - 40 - drop * 60, 1.4);
        }
    }

    // ---- 烙印：脚下星纹收拢 + 四道锁纹 + 压制暗光 ----
    if (stamp > 0)
    {
        var live = 1 - stamp;

        for (var gs = 0; gs < 2; gs++)
        {
            var gbase = -_t * 40 + gs * 45;
            for (var ge = 0; ge < 4; ge++)
            {
                var ga0 = gbase + ge * 90;
                var ga1 = gbase + (ge + 1) * 90;
                draw_set_alpha(_a * live * 0.55);
                draw_set_color((gs == 0) ? violet : deep);
                draw_line_width(_x + lengthdir_x(96, ga0), gy + lengthdir_y(96 * 0.30, ga0),
                    _x + lengthdir_x(96, ga1), gy + lengthdir_y(96 * 0.30, ga1), 2);
            }
        }

        for (var cl = 0; cl < 4; cl++)
        {
            var ca = cl * 90 + 45;
            var c0x = _x + lengthdir_x(88 * (1 - stamp * 0.5), ca);
            var c0y = gy + lengthdir_y(88 * (1 - stamp * 0.5) * 0.30, ca);
            draw_set_alpha(_a * live * 0.6);
            draw_set_color(pale);
            draw_line_width(c0x, c0y, _x + lengthdir_x(18, ca), _y - 20 + lengthdir_y(40, ca), 1.6);
        }

        draw_set_alpha(_a * live * 0.22);
        draw_set_color(deep);
        draw_ellipse(_x - 60, _y - 130, _x + 60, _y + 60, false);
    }

    gpu_set_blendmode(0);

    fx_glow(_x, seal_y, seal_r * 1.5, violet, _a * 0.4 * form);

    if (stamp > 0)
    {
        fx_ring(_x, gy, 150 * (1 - stamp * 0.55), 150 * (1 - stamp * 0.55) * 0.30, deep, _a * (1 - stamp) * 0.8, 4);
        fx_ring(_x, gy, 96 * (1 - stamp * 0.4), 96 * (1 - stamp * 0.4) * 0.30, violet, _a * (1 - stamp) * 0.6, 2);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 客星：一颗新星在目标头顶骤然点亮（长十字衍射芒），随后坍缩成一道自上而下的贯星光丝
function fx_chen_guest_star(_sx, _sy, _tx, _ty, _t, _a, _boost)
{
    var blue = make_color_rgb(120, 196, 255);
    var deep = make_color_rgb(58, 104, 200);
    var pale = make_color_rgb(238, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var form = clamp(_t / 0.35, 0, 1);
    var collapse = clamp((_t - 0.35) / 0.2, 0, 1);
    var strike_at = chen_hit_time("chen_guest_star");
    var strike = clamp((_t - 0.55) / max(strike_at - 0.55, 0.01), 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var nx = _tx + 30;
    var ny = _ty - 250;
    var gy = min(_ty + 150, room_height - 330);
    var big = _boost ? 1.5 : 1;

    gpu_set_blendmode(1);

    // ---- 新星点亮：四道长衍射芒 + 菱形弧边星核 ----
    if (strike < 1)
    {
        var spike = (70 + 100 * form) * big * (1 - collapse * 0.6);
        for (var s = 0; s < 4; s++)
        {
            var sa = s * 90 + _t * 40;
            var sl = (s mod 2 == 0) ? spike : spike * 0.55;
            draw_set_alpha(live * 0.35);
            draw_set_color(blue);
            draw_line_width(nx - lengthdir_x(sl, sa), ny - lengthdir_y(sl, sa),
                nx + lengthdir_x(sl, sa), ny + lengthdir_y(sl, sa), 9);
            draw_set_alpha(live * 0.9);
            draw_set_color(pale);
            draw_line_width(nx - lengthdir_x(sl, sa), ny - lengthdir_y(sl, sa),
                nx + lengthdir_x(sl, sa), ny + lengthdir_y(sl, sa), 2.4);
        }

        fx_star_shape(nx, ny, (18 + 24 * form) * big, _t * 120, gold, live * 0.95);
        fx_star_shape(nx, ny, (10 + 13 * form) * big, _t * 120, gold2, live);

        draw_set_alpha(live * 0.4 * form * (1 - collapse));
        draw_set_color(blue);
        draw_circle(nx, ny, 32 * big + form * 28, true);
    }

    // ---- 坍缩：自新星垂直贯下的光丝 ----
    if (collapse > 0)
    {
        var down = clamp(collapse + strike, 0, 1);
        var dy = lerp(ny, gy, down);
        draw_set_alpha(live * 0.2);
        draw_set_color(deep);
        draw_line_width(nx, ny, nx, dy, 28 * big);
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(nx, ny, nx, dy, 11 * big);
        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_line_width(nx, ny, nx, dy, 3);

        // 光丝上的菱形星屑
        for (var d = 0; d < 10; d++)
        {
            var du = frac(d * 0.137 + _t * 1.4);
            if (du > down) continue;
            var dx = nx + sin(d * 2.7 + _t * 20) * 18 * big;
            var dyy = lerp(ny, gy, du);
            fx_star_shape(dx, dyy, 5 + (d mod 3) * 2, _t * 200 + d * 30, gold, live * 0.85);
        }
    }

    // ---- 落地：星芒与地面光斑 ----
    if (strike > 0)
    {
        var sl2 = 1 - strike;
        draw_set_alpha(live * sl2 * 0.5);
        draw_set_color(pale);
        draw_circle(_tx, _ty - 20, 50 * big * sl2 + 8, false);
        draw_set_alpha(live * sl2 * 0.4);
        draw_set_color(deep);
        draw_ellipse(_tx - 120 * big, gy - 22, _tx + 120 * big, gy + 26, false);
    }

    gpu_set_blendmode(0);

    if (strike > 0)
    {
        fx_rays(_tx, _ty - 20, 10, 12, (56 + strike * 100) * big, _t * 160, pale, live * (1 - strike) * 0.85, 2.4);
        fx_sparks(_tx, _ty - 20, 16, 2.3, strike, 16, 140, blue, pale, live, 3.2);
        fx_ring(_tx, gy, (44 + strike * 140) * big, (44 + strike * 140) * big * 0.28, blue, live * (1 - strike) * 0.8, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 极星：一道极光光柱自天而降落在目标身上，柱内有流动的光幕与星尘
function fx_chen_polar_star(_x, _y, _t, _a)
{
    var blue = make_color_rgb(104, 190, 255);
    var deep = make_color_rgb(54, 104, 196);
    var pale = make_color_rgb(230, 248, 255);
    var gold = make_color_rgb(255, 222, 150);
    var gy = min(_y + 150, room_height - 330);

    var fall_at = chen_hit_time("chen_polar_star");
    var fall = clamp(_t / fall_at, 0, 1);
    var fade = clamp((1 - _t) / 0.25, 0, 1);
    var live = _a * fade;
    var w = 46 * fall;
    var top = _y - 430;

    // 地面：冰蓝光斑
    draw_set_alpha(live * 0.34);
    draw_set_color(deep);
    draw_ellipse(_x - 110, gy - 24, _x + 110, gy + 28, false);

    gpu_set_blendmode(1);

    // ---- 光柱：三层渐变矩形 ----
    draw_set_alpha(live * 0.16);
    draw_set_color(deep);
    draw_rectangle(_x - w * 1.5, top, _x + w * 1.5, gy, false);
    draw_set_alpha(live * 0.26);
    draw_set_color(blue);
    draw_rectangle(_x - w, top, _x + w, gy, false);
    draw_set_alpha(live * 0.5);
    draw_set_color(pale);
    draw_rectangle(_x - w * 0.35, top, _x + w * 0.35, gy, false);

    // ---- 柱内光幕：若干条竖直亮线，亮度沿时间流动 ----
    for (var cv = 0; cv < 8; cv++)
    {
        var cx = _x + (cv - 3.5) * (w * 0.36);
        var cw = 0.25 + 0.75 * abs(sin(_t * 9 + cv * 1.7));
        draw_set_alpha(live * 0.4 * cw);
        draw_set_color(pale);
        draw_line_width(cx, top + 20, cx, gy, 1.4 + cw);
    }

    // ---- 柱内下落的星尘 ----
    for (var sd = 0; sd < 12; sd++)
    {
        var sp = frac(_t * 1.4 + sd * 0.137);
        var sx = _x + sin(sd * 2.3 + _t * 3) * w * 1.1;
        var sy = top + sp * (gy - top);
        draw_set_alpha(live * sin(sp * pi) * 0.8);
        draw_set_color((sd mod 3 == 0) ? gold : pale);
        draw_circle(sx, sy, 1.6 + (sd mod 2) * 0.8, false);
    }

    // ---- 柱顶的星：十字星芒 ----
    var star_y = top + 20;
    draw_set_alpha(live * 0.85);
    draw_set_color(pale);
    draw_line_width(_x - 40, star_y, _x + 40, star_y, 2);
    draw_line_width(_x, star_y - 30, _x, star_y + 30, 2);
    draw_set_alpha(live * 0.5);
    draw_set_color(blue);
    draw_line_width(_x - 24, star_y - 24, _x + 24, star_y + 24, 1.6);
    draw_line_width(_x - 24, star_y + 24, _x + 24, star_y - 24, 1.6);

    // ---- 命中处的冰晶尖刺 ----
    var burst = clamp((_t - 0.2) / 0.3, 0, 1);
    if (burst > 0)
    {
        for (var ic = 0; ic < 10; ic++)
        {
            var ia = -170 + ic * 18;
            var il = (26 + (ic mod 3) * 16) * burst;
            var ix = _x + lengthdir_x(20, ia);
            var iy = gy + lengthdir_y(6, ia);
            draw_set_alpha(live * 0.7 * (1 - burst * 0.5));
            draw_set_color((ic mod 2 == 0) ? pale : blue);
            draw_triangle(ix - 4, iy, ix + 4, iy, ix + lengthdir_x(il, ia), iy + lengthdir_y(il, ia), false);
        }
    }

    gpu_set_blendmode(0);

    fx_ring(_x, gy, 60 + _t * 150, (60 + _t * 150) * 0.28, blue, live * 0.7, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星盾：六边形星纹护盾在角色身前凝出并缓缓旋转
function fx_chen_star_shield(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(232, 248, 255);
    var gold = make_color_rgb(255, 220, 150);

    var open = clamp(_t / 0.22, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var fade = clamp((1 - _t) / 0.25, 0, 1);
    var live = _a * fade;
    var cy = _y - 60 + sin(_t * 6) * 4;
    var r = 44 * open_e;
    var rot = _t * 60;

    if (r < 2)
    {
        draw_set_alpha(1);
        draw_set_color(c_white);
        return;
    }

    fx_glow(_x, cy, r * 1.6, blue, live * 0.3);

    gpu_set_blendmode(1);
    for (var e = 0; e < 6; e++)
    {
        var a0 = rot + e * 60;
        var a1 = rot + (e + 1) * 60;
        var b0 = -rot * 0.7 + e * 60;
        var b1 = -rot * 0.7 + (e + 1) * 60;

        // 外六边形
        draw_set_alpha(live * 0.85);
        draw_set_color(pale);
        draw_line_width(_x + lengthdir_x(r, a0), cy + lengthdir_y(r, a0),
            _x + lengthdir_x(r, a1), cy + lengthdir_y(r, a1), 2.2);
        // 内六边形（反向旋转）
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(_x + lengthdir_x(r * 0.62, b0), cy + lengthdir_y(r * 0.62, b0),
            _x + lengthdir_x(r * 0.62, b1), cy + lengthdir_y(r * 0.62, b1), 1.6);
        // 顶点小星
        draw_set_alpha(live * 0.9);
        draw_set_color(gold);
        draw_circle(_x + lengthdir_x(r, a0), cy + lengthdir_y(r, a0), 2.2, false);
    }

    // 中央星
    draw_set_alpha(live * 0.9);
    draw_set_color(pale);
    draw_line_width(_x - 10, cy, _x + 10, cy, 1.8);
    draw_line_width(_x, cy - 10, _x, cy + 10, 1.8);
    draw_circle(_x, cy, 3, false);

    // 两枚环绕光点
    for (var m = 0; m < 2; m++)
    {
        var ma = _t * 240 + m * 180;
        draw_set_alpha(live * 0.85);
        draw_set_color(pale);
        draw_circle(_x + lengthdir_x(r * 1.25, ma), cy + lengthdir_y(r * 1.25 * 0.45, ma), 2.4, false);
    }
    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 占星：占卜界面背后的星盘——三层刻度环、符文、星座连线与扫描指针
function fx_chen_astrolabe(_cx, _cy, _time, _a)
{
    var blue = make_color_rgb(96, 170, 255);
    var pale = make_color_rgb(214, 236, 255);
    var gold = make_color_rgb(255, 220, 150);
    var R = room_height * 0.34;

    gpu_set_blendmode(1);

    // 三层环 + 刻度
    for (var ring = 0; ring < 3; ring++)
    {
        var rr = R * (1 - ring * 0.22);
        var rot = _time * (10 + ring * 7) * ((ring mod 2 == 0) ? 1 : -1);

        draw_set_alpha(_a * (0.34 - ring * 0.07));
        draw_set_color(blue);
        draw_circle(_cx, _cy, rr, true);

        var ticks = 36 - ring * 10;
        for (var tk = 0; tk < ticks; tk++)
        {
            var ta = rot + tk * (360 / ticks);
            var inner = (tk mod 3 == 0) ? 0.90 : 0.955;
            draw_set_alpha(_a * ((tk mod 3 == 0) ? 0.5 : 0.28));
            draw_set_color((tk mod 3 == 0) ? pale : blue);
            draw_line_width(_cx + lengthdir_x(rr * inner, ta), _cy + lengthdir_y(rr * inner, ta),
                _cx + lengthdir_x(rr, ta), _cy + lengthdir_y(rr, ta), 1.4);
        }
    }

    // 外环的八枚符文
    for (var gl = 0; gl < 8; gl++)
    {
        var ga = _time * 6 + gl * 45;
        var gx = _cx + lengthdir_x(R * 1.06, ga);
        var gy2 = _cy + lengthdir_y(R * 1.06, ga);
        draw_set_alpha(_a * 0.42);
        draw_set_color(pale);

        switch (gl mod 4)
        {
            case 0:
                draw_line_width(gx - 7, gy2 - 7, gx + 7, gy2 + 7, 1.4);
                draw_line_width(gx + 7, gy2 - 7, gx - 7, gy2 + 7, 1.4);
                break;
            case 1:
                draw_circle(gx, gy2, 6, true);
                draw_line_width(gx, gy2 - 9, gx, gy2 + 9, 1.2);
                break;
            case 2:
                draw_line_width(gx - 7, gy2, gx + 7, gy2, 1.4);
                draw_line_width(gx, gy2 - 7, gx, gy2 + 7, 1.4);
                break;
            default:
                draw_line_width(gx - 6, gy2 + 6, gx, gy2 - 7, 1.4);
                draw_line_width(gx, gy2 - 7, gx + 6, gy2 + 6, 1.4);
                break;
        }
    }

    // 内层真实星宫：北斗、参宿、心宿
    var dip = fx_star_project("dipper", _cx - R * 0.40, _cy - R * 0.30, R * 0.30);
    fx_star_draw_chart(dip, _time, _a * 0.9, blue, pale, gold, 1.3, 2.2, 1);
    var ori = fx_star_project("orion", _cx + R * 0.40, _cy - R * 0.26, R * 0.32);
    fx_star_draw_chart(ori, _time, _a * 0.9, blue, pale, gold, 1.3, 2.2, 1);
    var hrt = fx_star_project("heart", _cx, _cy + R * 0.44, R * 0.22);
    fx_star_draw_chart(hrt, _time, _a * 0.9, blue, pale, gold, 1.3, 2.2, 1);

    // 外圈：黄道十二宫亮星（以黄极为投影中心，自然排成一圈）
    var zod = fx_star_project("zodiac", _cx, _cy, R * 1.0, 270, 66.56);
    fx_star_draw_chart(zod, _time, _a * 0.9, blue, pale, gold, 1.2, 2.0, 1);

    // 扫描指针：一道带渐隐尾迹的扇形扫光
    var sweep = _time * 40;
    for (var sw = 0; sw < 14; sw++)
    {
        var sa2 = sweep - sw * 3.2;
        draw_set_alpha(_a * 0.30 * (1 - sw / 14));
        draw_set_color(pale);
        draw_line_width(_cx, _cy, _cx + lengthdir_x(R, sa2), _cy + lengthdir_y(R, sa2), 2.4 - sw * 0.12);
    }

    // 中心星
    draw_set_alpha(_a * 0.7);
    draw_set_color(pale);
    draw_line_width(_cx - 16, _cy, _cx + 16, _cy, 1.6);
    draw_line_width(_cx, _cy - 16, _cx, _cy + 16, 1.6);
    draw_circle(_cx, _cy, 3, false);

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星星点点：牌堆底亮起的星连成一条线，汇成一道星光射向目标
function fx_chen_star_dots(_sx, _sy, _tx, _ty, _t, _a, _count)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(236, 250, 255);
    var gold = make_color_rgb(255, 222, 150);

    var n = clamp(_count, 1, 8);
    var light = clamp(_t / 0.4, 0, 1);
    var link = clamp((_t - 0.28) / 0.25, 0, 1);
    var beam_at = chen_hit_time("chen_star_dots");
    var beam = clamp((_t - 0.5) / max(beam_at - 0.5, 0.01), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    // 星点沿牌堆底一侧排成弧线
    var px = [0, 0, 0, 0, 0, 0, 0, 0];
    var py = [0, 0, 0, 0, 0, 0, 0, 0];
    for (var i = 0; i < n; i++)
    {
        var k = (n == 1) ? 0.5 : i / (n - 1);
        px[i] = _sx - 60 + k * 120;
        py[i] = _sy - 30 - sin(k * pi) * 34;
    }

    gpu_set_blendmode(1);

    // 逐颗点亮
    for (var s = 0; s < n; s++)
    {
        var lit = clamp(light * n - s, 0, 1);
        if (lit <= 0) continue;

        var tw = 0.7 + 0.3 * sin(_t * 30 + s * 1.9);
        draw_set_alpha(live * 0.4 * lit);
        draw_set_color(blue);
        draw_circle(px[s], py[s], 10 * tw, false);
        draw_set_alpha(live * 0.95 * lit);
        draw_set_color((s mod 3 == 0) ? gold : pale);
        draw_line_width(px[s] - 9 * tw, py[s], px[s] + 9 * tw, py[s], 1.6);
        draw_line_width(px[s], py[s] - 9 * tw, px[s], py[s] + 9 * tw, 1.6);
        draw_circle(px[s], py[s], 2.6, false);
    }

    // 星与星之间连线
    if (link > 0)
    {
        for (var l = 0; l < n - 1; l++)
        {
            var lk = clamp(link * (n - 1) - l, 0, 1);
            if (lk <= 0) continue;
            draw_set_alpha(live * 0.6 * lk);
            draw_set_color(pale);
            draw_line_width(px[l], py[l], lerp(px[l], px[l + 1], lk), lerp(py[l], py[l + 1], lk), 1.8);
        }
    }

    // 汇成一道星光射向目标
    if (beam > 0)
    {
        var mid_x = (px[0] + px[n - 1]) * 0.5;
        var mid_y = py[0] - 30;
        var bx = lerp(mid_x, _tx, beam);
        var by = lerp(mid_y, _ty - 10, beam);

        draw_set_alpha(live * 0.2);
        draw_set_color(blue);
        draw_line_width(mid_x, mid_y, bx, by, 22 * (1 - beam * 0.5));
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(mid_x, mid_y, bx, by, 9);
        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_line_width(mid_x, mid_y, bx, by, 3);

        // 沿光束滑动的亮点
        for (var b = 0; b < 5; b++)
        {
            var bu = frac(beam * 2 + b * 0.2);
            draw_set_alpha(live * 0.8);
            draw_set_color((b mod 2 == 0) ? gold : pale);
            draw_circle(lerp(mid_x, _tx, bu), lerp(mid_y, _ty - 10, bu), 2.2, false);
        }

        // 命中
        if (beam >= 1)
        {
            var ip = clamp((_t - 0.75) / 0.25, 0, 1);
            draw_set_alpha(live * (1 - ip) * 0.85);
            draw_set_color(pale);
            draw_circle(_tx, _ty - 10, 10 + ip * 30, true);
            for (var r = 0; r < 8; r++)
            {
                var ra = r * 45 + _t * 120;
                draw_line_width(_tx + lengthdir_x(8, ra), _ty - 10 + lengthdir_y(8, ra),
                    _tx + lengthdir_x(26 + ip * 34, ra), _ty - 10 + lengthdir_y(26 + ip * 34, ra), 1.8);
            }
        }
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星贯：一杆星辉长枪在身前凝成、蓄势后贯穿战场
// 枪头是明确的长枪刃（尖端细长、自枪尖向后逐渐变宽、根部收成枪座），命中体现穿刺而不是圆形光球
function fx_chen_star_beam(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(104, 188, 255);
    var deep = make_color_rgb(54, 100, 196);
    var pale = make_color_rgb(240, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 240, 190);
    var gy = min(_ty + 150, room_height - 330);

    var charge = clamp(_t / 0.3, 0, 1);
    var fly = clamp((_t - 0.3) / 0.25, 0, 1);
    var after_at = chen_hit_time("chen_star_beam");  // 与粒子触发共用同一个命中时刻
    var after = clamp((_t - after_at) / (1 - after_at), 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var ox = _sx + 40;
    var oy = _sy - 70;
    var ex = _tx;
    var ey = _ty - 20;
    var dir = point_direction(ox, oy, ex, ey);
    var perp = dir + 90;
    var dist = point_distance(ox, oy, ex, ey);

    // 枪身总长（3 费卡：做得很大）
    var len = 600;
    var head_len = 210;
    var head_w = 40;
    var shaft_w = 14;

    // 蓄势时枪在身前凝成并后拉，刺出时从身前贯穿到目标身后
    var fly_e = fly * fly * (3 - 2 * fly);
    var base_d = lerp(-160, dist + 320, fly_e);
    var bx = ox + lengthdir_x(base_d, dir);
    var by = oy + lengthdir_y(base_d, dir);
    var spear_a = live * charge;
    var tip_x = bx + lengthdir_x(len, dir);
    var tip_y = by + lengthdir_y(len, dir);

    // 枪身在地面的投影：离地越高越淡，逼近目标时变实
    if (charge > 0 && after < 0.3)
    {
        var spear_mid_y = (by + tip_y) * 0.5;
        fx_ground_shadow(lerp(bx, tip_x, 0.5), gy, 170, 24,
            spear_a * (0.35 + 0.65 * fly_e), max(0, gy - spear_mid_y));
    }

    gpu_set_blendmode(1);

    // ---- 蓄势：向枪身汇聚的光点 ----
    if (charge < 1)
    {
        for (var m = 0; m < 16; m++)
        {
            var ma = m * 23 + charge * 260;
            var md = 150 * (1 - charge);
            var mx = bx + lengthdir_x(len * 0.5, dir) + lengthdir_x(md, ma);
            var my = by + lengthdir_y(len * 0.5, dir) + lengthdir_y(md, ma);
            draw_set_alpha(live * 0.8 * charge);
            draw_set_color((m mod 3 == 0) ? gold : pale);
            draw_circle(mx, my, 2.2, false);
        }
    }

    // ---- 枪身柔光 ----
    draw_set_alpha(spear_a * 0.16);
    draw_set_color(deep);
    draw_line_width(bx, by, tip_x, tip_y, 48);

    // ---- 枪身：直接用精灵图（枪尖朝右，旋转到飞行方向） ----
    // 精灵已经水平裁紧、原点在中心，所以按内容宽度换算，枪尖正好落在飞行线末端。
    // 枪身用普通混合绘制：加法混合会把细长的枪尖和尾星冲淡，看起来像被切掉了。
    var lance_scale = len / sprite_get_width(spr_star_lance);
    gpu_set_blendmode(0);
    draw_sprite_ext(spr_star_lance, 0, lerp(bx, tip_x, 0.5), lerp(by, tip_y, 0.5),
        lance_scale, lance_scale, dir, c_white, spear_a);
    gpu_set_blendmode(1);

    // ---- 枪尖划出的碎光 ----
    for (var sh = 0; sh < 10; sh++)
    {
        var su = frac(_t * 2.4 + sh * 0.137);
        var sd = 40 + su * 320;
        var sx2 = tip_x - lengthdir_x(sd, dir) + lengthdir_x(sin(sh * 2.3 + _t * 12) * 30, perp);
        var sy2 = tip_y - lengthdir_y(sd, dir) + lengthdir_y(sin(sh * 2.3 + _t * 12) * 30, perp);
        fx_star_shape(sx2, sy2, 5 + (sh mod 3) * 3, _t * 200 + sh * 40,
            (sh mod 2 == 0) ? gold : make_color_rgb(255, 246, 200), spear_a * 0.85 * (1 - su));
    }

    // ---- 贯穿后的光轨 ----
    if (fly > 0)
    {
        draw_set_alpha(live * 0.22 * (1 - after));
        draw_set_color(blue);
        draw_line_width(ox, oy, ex, ey, 26);
        draw_set_alpha(live * 0.5 * (1 - after));
        draw_set_color(pale);
        draw_line_width(ox, oy, ex, ey, 4);
    }

    // ---- 命中：沿枪的方向拉出贯穿光带（穿刺感），地面留下灼痕 ----
    if (after > 0)
    {
        var al = 1 - after;

        draw_set_alpha(live * al * 0.4);
        draw_set_color(deep);
        draw_ellipse(_tx - 220, gy - 14, _tx + 220, gy + 18, false);
        draw_set_alpha(live * al * 0.6);
        draw_set_color(pale);
        draw_line_width(_tx - 170 * al, gy, _tx + 170 * al, gy, 2.6);

        // 贯穿光带：沿枪的方向前后延伸，而不是圆形光球
        draw_set_alpha(live * al * 0.35);
        draw_set_color(blue);
        draw_line_width(_tx - lengthdir_x(240 * al, dir), _ty - 20 - lengthdir_y(240 * al, dir),
            _tx + lengthdir_x(300 * al, dir), _ty - 20 + lengthdir_y(300 * al, dir), 18);
        draw_set_alpha(live * al * 0.6);
        draw_set_color(pale);
        draw_line_width(_tx - lengthdir_x(190 * al, dir), _ty - 20 - lengthdir_y(190 * al, dir),
            _tx + lengthdir_x(250 * al, dir), _ty - 20 + lengthdir_y(250 * al, dir), 7);
        draw_set_alpha(live * al * 0.95);
        draw_set_color(c_white);
        draw_line_width(_tx - lengthdir_x(140 * al, dir), _ty - 20 - lengthdir_y(140 * al, dir),
            _tx + lengthdir_x(200 * al, dir), _ty - 20 + lengthdir_y(200 * al, dir), 2.6);

        // 余韵：贯穿后的地面上升起缓慢冷却的余烬
        fx_afterglow_embers(_tx, gy, _t, 18, 320, gold, live * (1 - after * 0.5));
    }

    gpu_set_blendmode(0);

    if (after > 0)
    {
        var al2 = 1 - after;
        fx_ring(_tx, gy, 60 + after * 200, (60 + after * 200) * 0.28, blue, live * al2 * 0.8, 3);
        fx_sparks(_tx, _ty - 20, 20, 2.7, after, 20, 170, blue, pale, live, 3.6);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 同途：两名友方之间连起一条弧形光带，两端各凝出一枚星盾
function fx_chen_same_path(_x1, _y1, _x2, _y2, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(234, 248, 255);
    var gold = make_color_rgb(255, 222, 150);

    var open = clamp(_t / 0.25, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var fade = clamp((1 - _t) / 0.25, 0, 1);
    var live = _a * fade;

    var ax = _x1;
    var ay = _y1 - 60;
    var bx = _x2;
    var by = _y2 - 60;
    var cx = (ax + bx) * 0.5;
    var cy = min(ay, by) - 120;

    gpu_set_blendmode(1);

    // ---- 光带：两端亮、中段淡 ----
    var segs = 20;
    var prev_x = ax;
    var prev_y = ay;
    for (var s = 1; s <= segs; s++)
    {
        var u = (s / segs) * open_e;
        var px = lerp(lerp(ax, cx, u), lerp(cx, bx, u), u);
        var py = lerp(lerp(ay, cy, u), lerp(cy, by, u), u);
        var edge = abs(s / segs - 0.5) * 2;

        draw_set_alpha(live * (0.18 + 0.42 * edge));
        draw_set_color(blue);
        draw_line_width(prev_x, prev_y, px, py, 5 + 6 * edge);
        draw_set_alpha(live * (0.35 + 0.45 * edge));
        draw_set_color(pale);
        draw_line_width(prev_x, prev_y, px, py, 1.4 + 1.6 * edge);

        prev_x = px;
        prev_y = py;
    }

    // ---- 沿光带滑动的光珠 ----
    for (var b = 0; b < 3; b++)
    {
        var bu = frac(_t * 1.4 + b * 0.33);
        var bxp = lerp(lerp(ax, cx, bu), lerp(cx, bx, bu), bu);
        var byp = lerp(lerp(ay, cy, bu), lerp(cy, by, bu), bu);
        draw_set_alpha(live * 0.35 * open_e);
        draw_set_color(blue);
        draw_circle(bxp, byp, 8, false);
        draw_set_alpha(live * 0.9 * open_e);
        draw_set_color((b == 1) ? gold : pale);
        draw_circle(bxp, byp, 3, false);
    }

    // ---- 中段的符文刻度 ----
    for (var tk = 0; tk < 5; tk++)
    {
        var tu = 0.36 + tk * 0.07;
        var txp = lerp(lerp(ax, cx, tu), lerp(cx, bx, tu), tu);
        var typ = lerp(lerp(ay, cy, tu), lerp(cy, by, tu), tu);
        draw_set_alpha(live * 0.5 * open_e);
        draw_set_color(pale);
        draw_line_width(txp, typ - 7, txp, typ + 7, 1.4);
    }

    // ---- 两端的星盾 ----
    for (var e = 0; e < 2; e++)
    {
        var sxp = (e == 0) ? ax : bx;
        var syp = (e == 0) ? ay : by;
        var sp = clamp((_t - 0.12 - e * 0.12) / 0.2, 0, 1);
        if (sp <= 0) continue;

        var spr = 34 * sp * (1 + 0.1 * sin(_t * 8 + e));
        var srot = _t * 50 * (e == 0 ? 1 : -1);

        for (var he = 0; he < 6; he++)
        {
            var ha0 = srot + he * 60;
            var ha1 = srot + (he + 1) * 60;
            draw_set_alpha(live * 0.85 * sp);
            draw_set_color(pale);
            draw_line_width(sxp + lengthdir_x(spr, ha0), syp + lengthdir_y(spr, ha0),
                sxp + lengthdir_x(spr, ha1), syp + lengthdir_y(spr, ha1), 2);
        }

        draw_set_alpha(live * 0.9 * sp);
        draw_set_color(gold);
        draw_line_width(sxp - 8, syp, sxp + 8, syp, 1.6);
        draw_line_width(sxp, syp - 8, sxp, syp + 8, 1.6);
    }

    gpu_set_blendmode(0);

    for (var g = 0; g < 2; g++)
    {
        var gx = (g == 0) ? ax : bx;
        var gy2 = (g == 0) ? ay : by;
        var gp = clamp((_t - 0.12 - g * 0.12) / 0.2, 0, 1);
        if (gp > 0) fx_glow(gx, gy2, 34 * gp * 1.5, blue, live * 0.3 * gp);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 占卜界面：牌堆底的每张牌上方亮起一颗小星
function fx_chen_bottom_star(_x, _y, _time, _a)
{
    var tw = 0.7 + 0.3 * sin(_time * 5 + _x * 0.05);

    gpu_set_blendmode(1);
    draw_set_alpha(_a * 0.35 * tw);
    draw_set_color(make_color_rgb(110, 196, 255));
    draw_circle(_x, _y, 12, false);
    draw_set_alpha(_a * 0.95 * tw);
    draw_set_color(make_color_rgb(236, 250, 255));
    draw_line_width(_x - 10 * tw, _y, _x + 10 * tw, _y, 1.6);
    draw_line_width(_x, _y - 10 * tw, _x, _y + 10 * tw, 1.6);
    draw_circle(_x, _y, 2.4, false);
    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星引：一条星光长线自掌心牵向目标，线上的星被一点点引回施法者（不是扔光球）
function fx_chen_star_pull(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(56, 108, 196);
    var pale = make_color_rgb(234, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var form = clamp(_t / 0.3, 0, 1);
    var pull = clamp((_t - 0.25) / 0.5, 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var ax = _sx + 26;
    var ay = _sy - 110;
    var bx = _tx;
    var by = _ty - 30;
    var cx = (ax + bx) * 0.5;
    var cy = min(ay, by) - 190;

    gpu_set_blendmode(1);

    // ---- 掌心星图：牵引的源头 ----
    for (var r = 0; r < 3; r++)
    {
        var rr = (16 + r * 10) * form;
        draw_set_alpha(live * 0.5 * form);
        draw_set_color((r == 1) ? pale : blue);
        draw_circle(ax, ay, rr, true);
    }
    fx_star_shape(ax, ay, 13 * form, _t * 120, gold, live * 0.95);

    // ---- 星光长线：从掌心弯向目标，分段渐亮 ----
    var segs = 26;
    var prev_x = ax;
    var prev_y = ay;
    for (var s = 1; s <= segs; s++)
    {
        var u = (s / segs) * form;
        var px = lerp(lerp(ax, cx, u), lerp(cx, bx, u), u);
        var py = lerp(lerp(ay, cy, u), lerp(cy, by, u), u);
        var tension = 0.5 + 0.5 * sin(u * pi);

        draw_set_alpha(live * (0.2 + 0.35 * tension));
        draw_set_color(deep);
        draw_line_width(prev_x, prev_y, px, py, 10);
        draw_set_alpha(live * (0.45 + 0.4 * tension));
        draw_set_color(pale);
        draw_line_width(prev_x, prev_y, px, py, 2.2);

        prev_x = px;
        prev_y = py;
    }

    // ---- 线上的刻度星：沿途一串菱形星，被牵引着滑向掌心 ----
    for (var k = 0; k < 7; k++)
    {
        var ku = frac(k / 7 - pull * 0.9);
        if (ku > form) continue;
        var kx = lerp(lerp(ax, cx, ku), lerp(cx, bx, ku), ku);
        var ky = lerp(lerp(ay, cy, ku), lerp(cy, by, ku), ku);
        var ks = 7 + 5 * sin(ku * pi);
        fx_star_shape(kx, ky, ks, _t * 150 + k * 40, (k mod 2 == 0) ? gold : gold2, live * 0.9);
    }

    // ---- 目标身上的牵引环 ----
    draw_set_alpha(live * 0.45 * form);
    draw_set_color(blue);
    draw_ellipse(bx - 48, by - 18, bx + 48, by + 18, true);

    gpu_set_blendmode(0);

    // ---- 线头命中目标 ----
    var hit = clamp((_t - 0.28) / 0.25, 0, 1);
    if (hit > 0 && hit < 1)
    {
        fx_rays(bx, by, 8, 8, 40 + hit * 60, _t * 160, pale, live * (1 - hit) * 0.85, 2.2);
        fx_sparks(bx, by, 12, 1.9, hit, 12, 90, blue, pale, live, 3);
    }

    // ---- 被引回的星光入体 ----
    if (pull >= 1)
    {
        var ip = clamp((_t - 0.75) / 0.25, 0, 1);
        fx_glow(_sx, _sy - 70, 30 + ip * 30, gold, live * (1 - ip) * 0.8);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 回星引月：月牙悬在目标头顶，光索把目标拽向前场，随后一道月牙斩命中
function fx_chen_moon_pull(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(120, 190, 255);
    var pale = make_color_rgb(236, 246, 255);
    var gold = make_color_rgb(255, 226, 160);
    var gy = min(_ty + 150, room_height - 330);

    var form = clamp(_t / 0.25, 0, 1);
    var pull = clamp((_t - 0.2) / 0.35, 0, 1);
    var slash_at = chen_hit_time("chen_moon_pull");
    var slash = clamp((_t - slash_at) / (1 - slash_at), 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var mx = _tx + 26;
    var my = _ty - 200;
    var mr = 44 * form;

    gpu_set_blendmode(1);

    // ---- 月牙：外弧与内弧之间的扇形带 ----
    if (mr > 2)
    {
        var steps = 18;
        for (var i = 0; i < steps; i++)
        {
            var u0 = i / steps;
            var u1 = (i + 1) / steps;
            var a0 = -110 + u0 * 220;
            var a1 = -110 + u1 * 220;

            var ox0 = mx + lengthdir_x(mr, a0);
            var oy0 = my + lengthdir_y(mr, a0);
            var ox1 = mx + lengthdir_x(mr, a1);
            var oy1 = my + lengthdir_y(mr, a1);
            // 内弧圆心偏移，形成月牙
            var ix0 = mx + 16 + lengthdir_x(mr * 0.86, a0);
            var iy0 = my - 6 + lengthdir_y(mr * 0.86, a0);
            var ix1 = mx + 16 + lengthdir_x(mr * 0.86, a1);
            var iy1 = my - 6 + lengthdir_y(mr * 0.86, a1);

            draw_set_alpha(live * (0.25 + 0.55 * sin(u0 * pi)));
            draw_set_color(pale);
            draw_triangle(ox0, oy0, ox1, oy1, ix0, iy0, false);
            draw_triangle(ox1, oy1, ix1, iy1, ix0, iy0, false);
        }

        draw_set_alpha(live * 0.35);
        draw_set_color(blue);
        draw_circle(mx, my, mr * 1.25, true);
    }

    // ---- 光索：从月牙垂到目标身上，带滑动光珠 ----
    if (pull > 0 && slash < 1)
    {
        var steps2 = 12;
        var prev_x = mx;
        var prev_y = my + mr * 0.6;
        for (var s = 1; s <= steps2; s++)
        {
            var su = (s / steps2) * pull;
            var px = lerp(mx, _tx, su) + sin(su * pi) * 26;
            var py = lerp(my + mr * 0.6, _ty - 20, su);
            draw_set_alpha(live * 0.3);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, px, py, 6);
            draw_set_alpha(live * 0.75);
            draw_set_color(pale);
            draw_line_width(prev_x, prev_y, px, py, 1.8);
            prev_x = px;
            prev_y = py;
        }

        for (var b = 0; b < 5; b++)
        {
            var bu = frac(_t * 2.4 + b * 0.2);
            if (bu > pull) continue;
            var bx = lerp(mx, _tx, bu) + sin(bu * pi) * 26;
            var by = lerp(my + mr * 0.6, _ty - 20, bu);
            draw_set_alpha(live * 0.9);
            draw_set_color(gold);
            draw_circle(bx, by, 2.6, false);
        }
    }

    // ---- 地面：被牵引的月环 + 向内收拢的箭头纹 ----
    if (pull > 0)
    {
        var ring_r = 120 * (1 - pull * 0.45);
        for (var c = 0; c < 4; c++)
        {
            var ca = c * 90 + 45 + _t * 90;
            var c0x = _tx + lengthdir_x(ring_r, ca);
            var c0y = gy + lengthdir_y(ring_r * 0.30, ca);
            var c1x = _tx + lengthdir_x(ring_r * 0.72, ca);
            var c1y = gy + lengthdir_y(ring_r * 0.72 * 0.30, ca);
            draw_set_alpha(live * 0.55);
            draw_set_color(blue);
            draw_line_width(c0x - 7, c0y - 5, c1x, c1y, 1.8);
            draw_line_width(c0x + 7, c0y + 5, c1x, c1y, 1.8);
        }
    }

    // ---- 月牙斩 ----
    if (slash > 0)
    {
        var sl = 1 - slash;
        for (var k = 0; k < 10; k++)
        {
            var ku0 = k / 10;
            var ku1 = (k + 1) / 10;
            var ka0 = -60 + ku0 * 120 + slash * 40;
            var ka1 = -60 + ku1 * 120 + slash * 40;
            var kx0 = _tx + lengthdir_x(70, ka0);
            var ky0 = _ty - 20 + lengthdir_y(70, ka0);
            var kx1 = _tx + lengthdir_x(70, ka1);
            var ky1 = _ty - 20 + lengthdir_y(70, ka1);
            var kw = sin(ku0 * pi);
            draw_set_alpha(live * sl * (0.4 + 0.5 * kw));
            draw_set_color((k mod 2 == 0) ? pale : blue);
            draw_line_width(kx0, ky0, kx1, ky1, 2 + 6 * kw);
        }

        for (var sp = 0; sp < 12; sp++)
        {
            var sa = sp * 31 + 9;
            var sd = 26 + slash * (40 + (sp mod 3) * 18);
            draw_set_alpha(live * sl * 0.8);
            draw_set_color((sp mod 3 == 0) ? gold : pale);
            draw_circle(_tx + lengthdir_x(sd, sa), _ty - 20 + lengthdir_y(sd * 0.7, sa), 1.6 + (sp mod 2), false);
        }
    }

    gpu_set_blendmode(0);

    if (mr > 2) fx_glow(mx, my, mr * 1.6, blue, live * 0.3);
    if (pull > 0) fx_ring(_tx, gy, 120 * (1 - pull * 0.45), 120 * (1 - pull * 0.45) * 0.30, blue, live * 0.7, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 拾愿：弃牌堆上方浮起的星雾与愿望星点
function fx_chen_wish_mist(_cx, _cy, _time, _a)
{
    var blue = make_color_rgb(96, 170, 255);
    var pale = make_color_rgb(214, 236, 255);
    var gold = make_color_rgb(255, 222, 150);
    var R = room_height * 0.30;

    gpu_set_blendmode(1);

    // 星雾：若干团缓慢漂移的柔光
    for (var m = 0; m < 7; m++)
    {
        var ma = m * 51 + _time * 8;
        var md = R * (0.5 + 0.5 * abs(sin(m * 1.7)));
        var mx = _cx + lengthdir_x(md, ma);
        var my = _cy + lengthdir_y(md * 0.5, ma);
        for (var g = 0; g < 3; g++)
        {
            draw_set_alpha(_a * (0.05 - g * 0.012));
            draw_set_color(blue);
            draw_circle(mx, my, 90 - g * 22, false);
        }
    }

    // 愿望星点：上下浮动并闪烁
    for (var s = 0; s < 18; s++)
    {
        var sa = s * 37 + _time * 6;
        var sd = R * (0.35 + 0.65 * abs(sin(s * 2.1 + _time * 0.2)));
        var sx = _cx + lengthdir_x(sd, sa);
        var sy = _cy + lengthdir_y(sd * 0.55, sa) + sin(_time * 1.5 + s) * 8;
        var tw = 0.4 + 0.6 * abs(sin(_time * 2 + s * 1.3));

        draw_set_alpha(_a * 0.8 * tw);
        draw_set_color((s mod 4 == 0) ? gold : pale);
        draw_line_width(sx - 6 * tw, sy, sx + 6 * tw, sy, 1.3);
        draw_line_width(sx, sy - 6 * tw, sx, sy + 6 * tw, 1.3);
        draw_circle(sx, sy, 1.6, false);
    }

    // 两道交错的星座弧线
    for (var arc = 0; arc < 2; arc++)
    {
        var prev_x = 0;
        var prev_y = 0;
        for (var k = 0; k <= 20; k++)
        {
            var ku = k / 20;
            var ka = -150 + ku * 300 + arc * 180 + _time * (arc == 0 ? 6 : -6);
            var kx = _cx + lengthdir_x(R * (0.7 + arc * 0.2), ka);
            var ky = _cy + lengthdir_y(R * (0.7 + arc * 0.2) * 0.55, ka);
            if (k > 0)
            {
                draw_set_alpha(_a * 0.3);
                draw_set_color(blue);
                draw_line_width(prev_x, prev_y, kx, ky, 1.4);
            }
            prev_x = kx;
            prev_y = ky;
        }
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 落星：起势（夜空亮起）→ 高潮（大流星拖着长焰砸下，逼近时变大、地面投影变实）
//       → 命中（环形坑与裂纹）→ 余韵（冷却的坑与上升余烬）
function fx_chen_falling_star(_tx, _ty, _t, _a, _count)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(56, 104, 196);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var gy = min(_ty + 150, room_height - 330);
    var form = clamp(_t / 0.15, 0, 1);          // 起势
    var fall = clamp((_t - 0.12) / 0.36, 0, 1); // 高潮
    var fall_e = fall * fall;
    var hit_at = chen_hit_time("chen_falling_star");  // 与粒子触发共用同一个命中时刻
    var hit = clamp((_t - hit_at) / (1 - hit_at), 0, 1);  // 命中 + 余韵
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var ex = _tx;
    var ey = _ty - 10;
    var sx0 = ex - 260;
    var sy0 = ey - 620;
    var hx = lerp(sx0, ex, fall_e);
    var hy = lerp(sy0, ey, fall_e);
    var height = max(0, gy - hy);
    var near = clamp(1 - height / 560, 0, 1);
    var head_k = 0.7 + 0.6 * near;
    var fall_dir = point_direction(sx0, sy0, ex, ey);

    // ---- 起势：夜空被照亮前先压暗 ----
    if (form < 1) fx_stage_dim(sx0, sy0, 170, live * (1 - form) * 0.8);

    // ---- 地面投影 ----
    if (fall > 0 && fall < 1)
        fx_ground_shadow(hx, gy, 54 * head_k, 15 * head_k, live * (0.35 + 0.65 * near), height);

    gpu_set_blendmode(1);

    // ---- 坠落的大流星：三层长焰 + 带侧面的实体 + 菱形星核 ----
    if (fall < 1)
    {
        var prev_x = hx;
        var prev_y = hy;
        for (var s = 1; s <= 16; s++)
        {
            var tu = clamp(fall_e - s * 0.03, 0, 1);
            var k = 1 - s / 16;
            var tx2 = lerp(sx0, ex, tu);
            var ty2 = lerp(sy0, ey, tu);

            draw_set_alpha(live * 0.16 * k);
            draw_set_color(deep);
            draw_line_width(prev_x, prev_y, tx2, ty2, (46 * k + 4) * head_k);
            draw_set_alpha(live * 0.42 * k);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, tx2, ty2, (24 * k + 2) * head_k);
            draw_set_alpha(live * 0.75 * k);
            draw_set_color(gold);
            draw_line_width(prev_x, prev_y, tx2, ty2, (9 * k + 1) * head_k);

            prev_x = tx2;
            prev_y = ty2;
        }

        // 流星本体：带侧面的实体（正面亮、侧面暗）
        fx_shard3d(hx, hy, 74 * head_k, 22 * head_k, fall_dir, gold2, gold, c_white, live);
        fx_star_shape(hx, hy, 26 * head_k, _t * 300, gold, live * 0.95);
        fx_star_shape(hx, hy, 13 * head_k, _t * 300, gold2, live);
    }
    else
    {
        // ---- 命中：环形坑 + 放射裂纹 + 迸出的星屑 ----
        var hl = 1 - hit;

        draw_set_alpha(live * 0.4 * hl);
        draw_set_color(deep);
        draw_ellipse(ex - 140, gy - 34, ex + 140, gy + 40, false);

        for (var c = 0; c < 12; c++)
        {
            var ca = c * 30 + 12;
            var cr = (64 + (c mod 3) * 36) * (0.4 + 0.6 * hit);
            draw_set_alpha(live * 0.6 * hl);
            draw_set_color((c mod 2 == 0) ? pale : blue);
            draw_line_width(ex + lengthdir_x(20, ca), gy + lengthdir_y(6, ca),
                ex + lengthdir_x(cr, ca + 5), gy + lengthdir_y(cr * 0.28, ca + 5), 2);
        }

        var sparks = 8 + clamp(_count, 1, 6) * 4;
        for (var sp = 0; sp < sparks; sp++)
        {
            var sa = -170 + sp * (160 / sparks) + 6;
            var sd = 30 + hit * (70 + (sp mod 4) * 26);
            var sx2 = ex + lengthdir_x(sd, sa);
            var sy2 = gy + lengthdir_y(sd * 0.4, sa) - sin(hit * pi) * (40 + (sp mod 3) * 22);
            var dz = 0.3 + 0.7 * frac(sp * 0.613);
            fx_star_shape(sx2, sy2, (4 + (sp mod 3) * 2) * fx_depth_k(dz), _t * 260 + sp * 30,
                (sp mod 2 == 0) ? gold : gold2, live * hl * fx_depth_a(dz));
        }

        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(ex, ey, 64 * hl + 8, false);
    }

    gpu_set_blendmode(0);

    if (fall >= 1)
    {
        fx_ring(ex, gy, 60 + hit * 190, (60 + hit * 190) * 0.28, blue, live * (1 - hit) * 0.8, 3);
        fx_rays(ex, ey, 10, 12, 60 + hit * 110, _t * 160, pale, live * (1 - hit) * 0.85, 2.4);

        // 余韵：坑边缓慢上升的余烬
        fx_afterglow_embers(ex, gy, _t, 18, 260, gold, live * (1 - hit * 0.5));
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 盛大开场：聚光灯、星毯与幕布光带扫过战场，若为本回合首张牌再为施法者加冕
function fx_chen_grand_opening(_sx, _sy, _tx, _ty, _t, _a, _first)
{
    var blue = make_color_rgb(110, 190, 255);
    var pale = make_color_rgb(238, 248, 255);
    var gold = make_color_rgb(255, 220, 140);

    var open = clamp(_t / 0.3, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var hit = clamp((_t - 0.4) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var cx = _sx;
    var gy = min(_sy + 150, room_height - 330);
    var eg = min(_ty + 150, room_height - 330);

    gpu_set_blendmode(1);

    // ---- 星毯：地面透视椭圆 + 放射纹 ----
    for (var r = 0; r < 3; r++)
    {
        var rr = (150 - r * 40) * open_e;
        draw_set_alpha(live * (0.10 + r * 0.05));
        draw_set_color((r == 1) ? pale : blue);
        draw_ellipse(cx - rr, gy - rr * 0.28, cx + rr, gy + rr * 0.28, true);
    }

    for (var k = 0; k < 12; k++)
    {
        var ka = k * 30 + _t * 40;
        draw_set_alpha(live * 0.3 * open_e);
        draw_set_color(blue);
        draw_line_width(cx + lengthdir_x(40 * open_e, ka), gy + lengthdir_y(40 * open_e * 0.28, ka),
            cx + lengthdir_x(150 * open_e, ka), gy + lengthdir_y(150 * open_e * 0.28, ka), 1.5);
    }

    // ---- 聚光灯：自上方斜射向施法者与目标的光锥 ----
    for (var sp = 0; sp < 2; sp++)
    {
        var px = (sp == 0) ? cx : _tx;
        var pg = (sp == 0) ? gy : eg;
        var top_x = px - 60;
        var top_y = pg - 520;

        draw_set_alpha(live * 0.10 * open_e);
        draw_set_color(blue);
        draw_triangle(top_x - 12, top_y, top_x + 12, top_y, px + 86, pg, false);
        draw_triangle(top_x - 12, top_y, px + 86, pg, px - 86, pg, false);
        draw_set_alpha(live * 0.12 * open_e);
        draw_set_color(pale);
        draw_triangle(top_x - 5, top_y, top_x + 5, top_y, px + 34, pg, false);
        draw_triangle(top_x - 5, top_y, px + 34, pg, px - 34, pg, false);

        // 光锥内的浮尘
        for (var d = 0; d < 8; d++)
        {
            var du = frac(_t * 0.9 + d * 0.13 + sp * 0.3);
            var dx = lerp(top_x, px + (d - 3.5) * 16, du);
            var dy = lerp(top_y, pg, du);
            draw_set_alpha(live * 0.6 * open_e * sin(du * pi));
            draw_set_color((d mod 3 == 0) ? gold : pale);
            draw_circle(dx, dy, 1.6, false);
        }
    }

    // ---- 幕布光带：自两侧向中央合拢 ----
    for (var cb = 0; cb < 2; cb++)
    {
        var side = (cb == 0) ? -1 : 1;
        var bx = lerp(cx + side * 420, cx + side * 30, open_e);
        draw_set_alpha(live * 0.22 * open_e);
        draw_set_color(blue);
        draw_line_width(bx, gy - 420, bx + side * 26, gy + 30, 44);
        draw_set_alpha(live * 0.4 * open_e);
        draw_set_color(pale);
        draw_line_width(bx, gy - 420, bx + side * 26, gy + 30, 8);
    }

    // ---- 飘落的星屑 ----
    for (var cf = 0; cf < 16; cf++)
    {
        var cp = frac(_t * 1.3 + cf * 0.117);
        var cfx = cx + (frac(cf * 0.37) - 0.5) * 520;
        var cfy = gy - 420 + cp * 440;
        draw_set_alpha(live * sin(cp * pi) * 0.8);
        draw_set_color((cf mod 3 == 0) ? gold : pale);
        draw_circle(cfx + sin(cp * 6 + cf) * 10, cfy, 1.6 + (cf mod 2), false);
    }

    // ---- 首张牌：金色加冕 ----
    if (_first)
    {
        var crown_y = _sy - 150;
        for (var c = 0; c < 5; c++)
        {
            var ca = -90 + (c - 2) * 26;
            var cl = 26 * open_e;
            draw_set_alpha(live * 0.85 * open_e);
            draw_set_color(gold);
            draw_line_width(cx + lengthdir_x(22, ca), crown_y + lengthdir_y(22, ca),
                cx + lengthdir_x(22 + cl, ca), crown_y + lengthdir_y(22 + cl, ca), 2.2);
            draw_circle(cx + lengthdir_x(22 + cl, ca), crown_y + lengthdir_y(22 + cl, ca), 3, false);
        }
        draw_set_alpha(live * 0.5 * open_e);
        draw_set_color(gold);
        draw_circle(cx, crown_y, 22, true);
    }

    // ---- 命中目标 ----
    if (hit > 0)
    {
        var hl = 1 - hit;
        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(_tx, _ty - 20, 50 * hl + 8, false);

        for (var hr = 0; hr < 8; hr++)
        {
            var ha = hr * 45 + _t * 160;
            draw_set_alpha(live * hl * 0.85);
            draw_set_color((hr mod 2 == 0) ? gold : pale);
            draw_line_width(_tx + lengthdir_x(10, ha), _ty - 20 + lengthdir_y(10, ha),
                _tx + lengthdir_x(40 + hit * 60, ha), _ty - 20 + lengthdir_y(40 + hit * 60, ha), 2.2);
        }
    }

    gpu_set_blendmode(0);

    if (hit > 0) fx_ring(_tx, eg, 40 + hit * 120, (40 + hit * 120) * 0.28, blue, live * (1 - hit) * 0.8, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 步天：脚下亮起一级级上升的星光阶梯，护甲星纹与星光同时凝出
function fx_chen_walk_sky(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 222, 150);
    var gy = min(_y + 150, room_height - 330);

    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    // ---- 星光阶梯：六级透视台阶，自下而上依次点亮 ----
    for (var st = 0; st < 6; st++)
    {
        var lit = clamp((_t - st * 0.07) / 0.12, 0, 1);
        if (lit <= 0) continue;

        var k = st / 5;
        var sy = gy - st * 34;
        var half = lerp(96, 54, k);
        var skew = lerp(30, 14, k);

        draw_set_alpha(live * (0.20 + 0.25 * lit));
        draw_set_color(blue);
        draw_triangle(_x - half, sy, _x + half, sy, _x + half - skew, sy - 12, false);
        draw_triangle(_x - half, sy, _x + half - skew, sy - 12, _x - half - skew, sy - 12, false);

        draw_set_alpha(live * (0.5 + 0.4 * lit));
        draw_set_color(pale);
        draw_line_width(_x - half, sy, _x + half, sy, 2);

        draw_set_alpha(live * lit * 0.9);
        draw_set_color(gold);
        draw_circle(_x - half, sy, 2.2, false);
        draw_circle(_x + half, sy, 2.2, false);
    }

    // ---- 上升的光尘 ----
    for (var d = 0; d < 12; d++)
    {
        var dp = frac(_t * 1.2 + d * 0.137);
        var dx = _x + sin(d * 2.1 + _t * 2) * (60 - dp * 30);
        var dy = gy - dp * 210;
        draw_set_alpha(live * sin(dp * pi) * 0.75);
        draw_set_color((d mod 3 == 0) ? gold : pale);
        draw_circle(dx, dy, 1.6 + (d mod 2), false);
    }

    // ---- 护甲星纹：胸前的六边形盾 ----
    var armor = clamp((_t - 0.35) / 0.25, 0, 1);
    if (armor > 0)
    {
        var ar = 36 * armor;
        var ay = _y - 60;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 40 + e * 60;
            var a1 = _t * 40 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * armor);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(ar, a0), ay + lengthdir_y(ar, a0),
                _x + lengthdir_x(ar, a1), ay + lengthdir_y(ar, a1), 2);
        }
        draw_set_alpha(live * 0.9 * armor);
        draw_set_color(gold);
        draw_line_width(_x - 9, ay, _x + 9, ay, 1.6);
        draw_line_width(_x, ay - 9, _x, ay + 9, 1.6);
    }

    // ---- 星光入体 ----
    var star = clamp((_t - 0.5) / 0.3, 0, 1);
    if (star > 0)
    {
        var sx = _x + sin(star * pi) * 24;
        var sy2 = lerp(gy - 180, _y - 70, star);
        draw_set_alpha(live * 0.9);
        draw_set_color(gold);
        draw_line_width(sx - 12, sy2, sx + 12, sy2, 1.8);
        draw_line_width(sx, sy2 - 12, sx, sy2 + 12, 1.8);
        draw_circle(sx, sy2, 3, false);
    }

    gpu_set_blendmode(0);

    if (armor > 0) fx_glow(_x, _y - 60, 50 * armor, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 分野：两张牌影升起，一道星线把空间一分为二，星尘落在牌影上化作【繁星】
function fx_chen_divide(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 222, 150);

    var rise = clamp(_t / 0.3, 0, 1);
    var rise_e = rise * rise * (3 - 2 * rise);
    var cut = clamp((_t - 0.3) / 0.25, 0, 1);
    var mark = clamp((_t - 0.5) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var cy = _y - 110;

    // 两张牌影：自胸前向两侧展开
    for (var c = 0; c < 2; c++)
    {
        var side = (c == 0) ? -1 : 1;
        var gx = _x + side * (46 + rise_e * 44);
        var gy = cy - rise_e * 30;
        var ang = side * (8 + rise_e * 10);
        fx_card_ghost(gx, gy, 60, 84, ang, blue, live * (0.5 + 0.4 * rise_e));

        // 牌影上的繁星
        if (mark > 0)
        {
            gpu_set_blendmode(1);
            for (var s = 0; s < 4; s++)
            {
                var sa = s * 90 + _t * 120;
                var sd = 18 + s * 6;
                var sx = gx + lengthdir_x(sd, sa);
                var sy = gy + lengthdir_y(sd * 1.3, sa);
                var tw = 0.6 + 0.4 * sin(_t * 20 + s * 2);
                draw_set_alpha(live * mark * 0.9);
                draw_set_color(gold);
                draw_line_width(sx - 7 * tw, sy, sx + 7 * tw, sy, 1.5);
                draw_line_width(sx, sy - 7 * tw, sx, sy + 7 * tw, 1.5);
                draw_circle(sx, sy, 1.8, false);
            }
            gpu_set_blendmode(0);
        }
    }

    // 一分为二的星线
    if (cut > 0)
    {
        gpu_set_blendmode(1);
        var x1 = _x - 190;
        var y1 = cy - 120;
        var x2 = lerp(x1, _x + 190, cut);
        var y2 = lerp(y1, cy + 120, cut);

        draw_set_alpha(live * 0.2);
        draw_set_color(blue);
        draw_line_width(x1, y1, x2, y2, 26);
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(x1, y1, x2, y2, 9);
        draw_set_alpha(live * 0.95);
        draw_set_color(pale);
        draw_line_width(x1, y1, x2, y2, 2.6);

        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_line_width(x2 - 22, y2, x2 + 22, y2, 2);
        draw_line_width(x2, y2 - 22, x2, y2 + 22, 2);
        draw_circle(x2, y2, 4, false);

        for (var sp = 0; sp < 12; sp++)
        {
            var su = frac(sp * 0.083 + _t * 0.6);
            if (su > cut) continue;
            var px = lerp(x1, _x + 190, su);
            var py = lerp(y1, cy + 120, su);
            draw_set_alpha(live * 0.75);
            draw_set_color((sp mod 3 == 0) ? gold : pale);
            draw_circle(px + sin(sp * 2.3) * 14, py + cos(sp * 1.7) * 14, 1.6 + (sp mod 2), false);
        }
        gpu_set_blendmode(0);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星驰：三条倾斜星轨高速环绕，带速度线与流星尾迹
function fx_chen_swift_star(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 200, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 226, 160);

    var open = clamp(_t / 0.2, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 60;

    gpu_set_blendmode(1);

    // 三条倾斜星轨：每条由虚线段组成，越转越快
    for (var ring = 0; ring < 3; ring++)
    {
        var rx = (150 - ring * 26) * open;
        var ry = rx * 0.32;
        var tilt = (ring - 1) * 16;
        var ct = dcos(tilt);
        var st = dsin(tilt);
        var rot = _t * (520 + ring * 180) * ((ring mod 2 == 0) ? 1 : -1);

        for (var seg = 0; seg < 28; seg++)
        {
            if ((seg + ring * 3) mod 7 >= 5) continue;

            var a0 = rot + seg * (360 / 28);
            var a1 = a0 + (360 / 28) * 0.9;
            var bx0 = lengthdir_x(rx, a0);
            var by0 = lengthdir_y(ry, a0);
            var bx1 = lengthdir_x(rx, a1);
            var by1 = lengthdir_y(ry, a1);

            var near = 0.5 + 0.5 * sin(degtorad(a0));
            draw_set_alpha(live * (0.25 + 0.5 * near));
            draw_set_color((ring == 1) ? pale : blue);
            draw_line_width(_x + bx0 * ct - by0 * st, cy + bx0 * st + by0 * ct,
                _x + bx1 * ct - by1 * st, cy + bx1 * st + by1 * ct, 1.6 + 2.4 * near);
        }
    }

    // 速度线：水平掠过的细长光丝
    for (var sl = 0; sl < 12; sl++)
    {
        var sp = frac(_t * 2.2 + sl * 0.083);
        var sy = cy - 110 + sl * 20;
        var sx = _x - 220 + sp * 440;
        draw_set_alpha(live * sin(sp * pi) * 0.5);
        draw_set_color((sl mod 3 == 0) ? gold : pale);
        draw_line_width(sx, sy, sx + 46, sy, 1.4);
    }

    // 一颗高速绕行的流星
    var ma = _t * 900;
    var mx = _x + lengthdir_x(120 * open, ma);
    var my = cy + lengthdir_y(120 * open * 0.32, ma);
    for (var mt = 1; mt <= 8; mt++)
    {
        var ta = ma - mt * 9;
        draw_set_alpha(live * 0.7 * (1 - mt / 8));
        draw_set_color(gold);
        draw_line_width(mx, my, _x + lengthdir_x(120 * open, ta), cy + lengthdir_y(120 * open * 0.32, ta), 4 - mt * 0.4);
    }
    draw_set_alpha(live * 0.95);
    draw_set_color(pale);
    draw_circle(mx, my, 4, false);

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 60 * open, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 同尘：一条星尘光链从尘连到另一名角色，末端凝出可借星光的符文
function fx_chen_share_dust(_x, _y, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 222, 150);

    var open = clamp(_t / 0.3, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var ax = _x + 24;
    var ay = _y - 70;
    var bx = _tx - 24;
    var by = _ty - 70;
    var cx = (ax + bx) * 0.5;
    var cy = min(ay, by) - 110;

    gpu_set_blendmode(1);

    // 星尘光链
    var segs = 22;
    var prev_x = ax;
    var prev_y = ay;
    for (var s = 1; s <= segs; s++)
    {
        var u = (s / segs) * open_e;
        var px = lerp(lerp(ax, cx, u), lerp(cx, bx, u), u);
        var py = lerp(lerp(ay, cy, u), lerp(cy, by, u), u);

        if (s mod 2 == 0)
        {
            draw_set_alpha(live * 0.3);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, px, py, 6);
            draw_set_alpha(live * 0.8);
            draw_set_color(pale);
            draw_line_width(prev_x, prev_y, px, py, 1.8);
        }

        prev_x = px;
        prev_y = py;
    }

    // 沿链滑动的星尘
    for (var b = 0; b < 6; b++)
    {
        var bu = frac(_t * 1.6 + b * 0.167);
        if (bu > open_e) continue;
        draw_set_alpha(live * 0.9);
        draw_set_color((b mod 2 == 0) ? gold : pale);
        draw_circle(lerp(lerp(ax, cx, bu), lerp(cx, bx, bu), bu),
            lerp(lerp(ay, cy, bu), lerp(cy, by, bu), bu), 2.4, false);
    }

    // 末端的星光符文
    var rune = clamp((_t - 0.3) / 0.25, 0, 1);
    if (rune > 0)
    {
        var rr = 30 * rune;
        var rot = _t * 70;

        draw_set_alpha(live * 0.7 * rune);
        draw_set_color(blue);
        draw_circle(bx, by, rr, true);

        for (var e = 0; e < 4; e++)
        {
            var a0 = rot + e * 90;
            var a1 = rot + (e + 1) * 90;
            draw_set_alpha(live * 0.8 * rune);
            draw_set_color(pale);
            draw_line_width(bx + lengthdir_x(rr * 0.7, a0), by + lengthdir_y(rr * 0.7, a0),
                bx + lengthdir_x(rr * 0.7, a1), by + lengthdir_y(rr * 0.7, a1), 1.8);
        }

        draw_set_alpha(live * 0.95 * rune);
        draw_set_color(gold);
        draw_line_width(bx - 12, by, bx + 12, by, 1.8);
        draw_line_width(bx, by - 12, bx, by + 12, 1.8);
        draw_circle(bx, by, 3.2, false);
    }

    gpu_set_blendmode(0);

    if (rune > 0) fx_glow(bx, by, 46 * rune, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 紫微垣：脚下常驻的紫微星官图——双环、十五星官连线与头顶的北辰弧
function fx_chen_purple_enclosure(_x, _y, _time, _pulse, _a)
{
    var violet = make_color_rgb(160, 132, 255);
    var deep = make_color_rgb(84, 66, 170);
    var pale = make_color_rgb(236, 228, 255);
    var gold = make_color_rgb(255, 224, 160);

    var gy = min(_y + 150, room_height - 330);
    var breathe = 0.5 + 0.5 * sin(_time * 1.2);
    var live = _a * (0.75 + breathe * 0.15 + _pulse * 0.4);
    var R = 165 + breathe * 5 + _pulse * 14;

    gpu_set_blendmode(1);

    // ---- 地面双环 + 刻度 ----
    draw_set_alpha(live * 0.34);
    draw_set_color(violet);
    draw_ellipse(_x - R, gy - R * 0.30, _x + R, gy + R * 0.30, true);
    draw_set_alpha(live * 0.22);
    draw_set_color(pale);
    draw_ellipse(_x - R * 0.66, gy - R * 0.66 * 0.30, _x + R * 0.66, gy + R * 0.66 * 0.30, true);

    for (var tk = 0; tk < 30; tk++)
    {
        var ta = _time * 8 + tk * 12;
        var tr = (tk mod 5 == 0) ? 0.84 : 0.93;
        draw_set_alpha(live * ((tk mod 5 == 0) ? 0.6 : 0.3));
        draw_set_color((tk mod 5 == 0) ? pale : violet);
        draw_line_width(_x + lengthdir_x(R * tr, ta), gy + lengthdir_y(R * tr * 0.30, ta),
            _x + lengthdir_x(R, ta), gy + lengthdir_y(R * 0.30, ta), 1.6);
    }

    // ---- 紫微垣的真实星官：压扁成地面透视 ----
    var zw = fx_star_project("ziwei", _x, gy, R * 1.15);
    for (var zk = 0; zk < zw.count; zk++) zw.y[zk] = gy + (zw.y[zk] - gy) * 0.30;
    fx_star_draw_chart(zw, _time, live, deep, pale, gold, 1.4, 2.2, 1);

    // ---- 头顶的北辰：勾陈一、北极二、北极一、勾陈四的真实相对位置 ----
    var hy = _y - 170;
    var pol = fx_star_project("ziwei", _x, hy, 96);
    for (var h = 0; h < 4; h++)
    {
        var hx = pol.x[h];
        var hyy = pol.y[h];
        var htw = 0.5 + 0.5 * abs(sin(_time * 1.8 + h * 2.1));

        if (h == 1 || h == 2)
        {
            draw_set_alpha(live * 0.35);
            draw_set_color(violet);
            draw_line_width(pol.x[h - 1], pol.y[h - 1], hx, hyy, 1.2);
        }
        if (h == 3)
        {
            draw_set_alpha(live * 0.35);
            draw_set_color(violet);
            draw_line_width(pol.x[0], pol.y[0], hx, hyy, 1.2);
        }

        draw_set_alpha(live * 0.3 * htw);
        draw_set_color(violet);
        draw_circle(hx, hyy, 9 * htw, false);
        fx_star_shape(hx, hyy, 6 + htw * 5, _time * 20, make_color_rgb(255, 214, 110), live * (0.55 + 0.4 * htw));
        fx_star_shape(hx, hyy, 3 + htw * 2.5, _time * 20, make_color_rgb(255, 246, 200), live * (0.55 + 0.4 * htw));
    }

    // ---- 触发脉冲：紫微星闪一下 ----
    if (_pulse > 0)
    {
        draw_set_alpha(live * _pulse * 0.6);
        draw_set_color(pale);
        draw_line_width(_x - 34, gy, _x + 34, gy, 2);
        draw_line_width(_x, gy - 16, _x, gy + 16, 2);
        draw_circle(_x, gy, 6 + _pulse * 10, true);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星轨：抽到时三条星轨环绕周身，两点金色星辉升向头顶（预告下回合的费用）
function fx_chen_star_orbit(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 222, 150);

    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 70;

    gpu_set_blendmode(1);

    // 三条星轨：依次展开，各带一颗拖尾的星
    for (var ring = 0; ring < 3; ring++)
    {
        var open = clamp((_t - ring * 0.1) / 0.25, 0, 1);
        if (open <= 0) continue;

        var rx = (96 + ring * 26) * open;
        var ry = rx * 0.34;
        var tilt = (ring - 1) * 22;
        var ct = dcos(tilt);
        var st = dsin(tilt);
        var rot = _t * (260 + ring * 90) * ((ring mod 2 == 0) ? 1 : -1);

        for (var seg = 0; seg < 30; seg++)
        {
            if ((seg + ring * 4) mod 6 >= 4) continue;

            var a0 = rot + seg * 12;
            var a1 = a0 + 10;
            var bx0 = lengthdir_x(rx, a0);
            var by0 = lengthdir_y(ry, a0);
            var bx1 = lengthdir_x(rx, a1);
            var by1 = lengthdir_y(ry, a1);
            var near = 0.5 + 0.5 * sin(degtorad(a0));

            draw_set_alpha(live * open * (0.2 + 0.45 * near));
            draw_set_color((ring == 1) ? pale : blue);
            draw_line_width(_x + bx0 * ct - by0 * st, cy + bx0 * st + by0 * ct,
                _x + bx1 * ct - by1 * st, cy + bx1 * st + by1 * ct, 1.4 + 2 * near);
        }

        var ha = rot;
        var hbx = lengthdir_x(rx, ha);
        var hby = lengthdir_y(ry, ha);
        var hx = _x + hbx * ct - hby * st;
        var hy = cy + hbx * st + hby * ct;

        for (var tr = 1; tr <= 7; tr++)
        {
            var ta = ha - tr * 8 * ((ring mod 2 == 0) ? 1 : -1);
            var tbx = lengthdir_x(rx, ta);
            var tby = lengthdir_y(ry, ta);
            draw_set_alpha(live * open * 0.6 * (1 - tr / 7));
            draw_set_color(gold);
            draw_line_width(hx, hy, _x + tbx * ct - tby * st, cy + tbx * st + tby * ct, 3.4 - tr * 0.4);
        }

        draw_set_alpha(live * open * 0.95);
        draw_set_color(pale);
        draw_line_width(hx - 10, hy, hx + 10, hy, 1.8);
        draw_line_width(hx, hy - 10, hx, hy + 10, 1.8);
        draw_circle(hx, hy, 3.4, false);
    }

    // 两点星辉：螺旋升向头顶
    for (var m = 0; m < 2; m++)
    {
        var mp = clamp((_t - 0.3 - m * 0.12) / 0.5, 0, 1);
        if (mp <= 0) continue;

        var me = mp * mp * (3 - 2 * mp);
        var ma = m * 180 + me * 420;
        var mr = 60 * (1 - me);
        var mx = _x + lengthdir_x(mr, ma);
        var my = cy - 40 - me * 150 + lengthdir_y(mr * 0.34, ma);

        draw_set_alpha(live * 0.5 * sin(mp * pi));
        draw_set_color(gold);
        draw_circle(mx, my, 12, false);
        draw_set_alpha(live * 0.95 * sin(mp * pi));
        draw_set_color(pale);
        draw_line_width(mx - 12, my, mx + 12, my, 1.8);
        draw_line_width(mx, my - 12, mx, my + 12, 1.8);
        draw_circle(mx, my, 3.2, false);
    }

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 70, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星如雨：一片星雨斜向落在目标身上；击杀时一点星光升回施法者
function fx_chen_star_rain(_tx, _ty, _t, _a, _kill)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(56, 104, 196);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 222, 150);
    var gy = min(_ty + 150, room_height - 330);

    for (var i = 0; i < 14; i++)
    {
        var delay = i * 0.045;
        var u = clamp((_t - delay) / 0.34, 0, 1);
        if (u <= 0) continue;

        var ex = _tx + (frac(i * 0.37) - 0.5) * 150;
        var ey = gy - 10 + (frac(i * 0.61) - 0.5) * 40;
        var sx0 = ex - 150;
        var sy0 = ey - 520;

        if (u < 1)
        {
            var ue = u * u;
            var hx = lerp(sx0, ex, ue);
            var hy = lerp(sy0, ey, ue);

            gpu_set_blendmode(1);
            var prev_x = hx;
            var prev_y = hy;
            for (var s = 1; s <= 8; s++)
            {
                var tu = clamp(ue - s * 0.04, 0, 1);
                var k = 1 - s / 8;
                draw_set_alpha(_a * 0.18 * k);
                draw_set_color(deep);
                draw_line_width(prev_x, prev_y, lerp(sx0, ex, tu), lerp(sy0, ey, tu), 14 * k + 2);
                draw_set_alpha(_a * 0.55 * k);
                draw_set_color(blue);
                draw_line_width(prev_x, prev_y, lerp(sx0, ex, tu), lerp(sy0, ey, tu), 6 * k + 1);
                draw_set_alpha(_a * 0.9 * k);
                draw_set_color(pale);
                draw_line_width(prev_x, prev_y, lerp(sx0, ex, tu), lerp(sy0, ey, tu), 2 * k + 0.5);
                prev_x = lerp(sx0, ex, tu);
                prev_y = lerp(sy0, ey, tu);
            }

            var ra = _t * 500 + i * 33;
            draw_set_alpha(_a * 0.9);
            draw_set_color(pale);
            draw_line_width(hx - lengthdir_x(18, ra), hy - lengthdir_y(18, ra),
                hx + lengthdir_x(18, ra), hy + lengthdir_y(18, ra), 1.8);
            draw_line_width(hx - lengthdir_x(18, ra + 90), hy - lengthdir_y(18, ra + 90),
                hx + lengthdir_x(18, ra + 90), hy + lengthdir_y(18, ra + 90), 1.8);
            draw_circle(hx, hy, 3.2, false);
            gpu_set_blendmode(0);
        }
        else
        {
            var ip = clamp((_t - delay - 0.34) / 0.25, 0, 1);
            if (ip >= 1) continue;
            // 每颗星独立的命中粒子（由演出函数自己发射，保证与主体同步）
            if (ip < 0.035 && instance_exists(obj_hand_controller))
            {
                for (var hp = 0; hp < 5; hp++)
                {
                    var ha = random(360);
                    obj_hand_controller.vfx_spawn_particle(ex, ey - 4,
                        lengthdir_x(random_range(1, 3.2), ha), lengthdir_y(random_range(1, 3.2), ha) - 1,
                        random_range(12, 20), random_range(2, 4), "glow", make_color_rgb(255, 222, 150), -0.02, 2);
                }
            }

            gpu_set_blendmode(1);
            draw_set_alpha(_a * (1 - ip) * 0.45);
            draw_set_color(pale);
            draw_ellipse(ex - 16 - ip * 26, ey - 5 - ip * 6, ex + 16 + ip * 26, ey + 5 + ip * 6, true);

            for (var sp = 0; sp < 6; sp++)
            {
                var sa = sp * 60 + i * 23;
                var sd = 10 + ip * (22 + (sp mod 3) * 12);
                draw_set_alpha(_a * (1 - ip) * 0.8);
                draw_set_color((sp mod 3 == 0) ? gold : pale);
                draw_circle(ex + lengthdir_x(sd, sa), ey + lengthdir_y(sd * 0.5, sa) - ip * 18, 1.4 + (sp mod 2), false);
            }
            gpu_set_blendmode(0);
        }
    }

    // 击杀：一点星光升向施法者方向
    if (_kill)
    {
        var kp = clamp((_t - 0.7) / 0.3, 0, 1);
        if (kp > 0)
        {
            gpu_set_blendmode(1);
            var kx = lerp(_tx, _tx - 260, kp);
            var ky = _ty - 40 - sin(kp * pi) * 120;
            draw_set_alpha(_a * 0.9 * (1 - kp * 0.5));
            draw_set_color(gold);
            draw_circle(kx, ky, 10, false);
            draw_line_width(kx - 12, ky, kx + 12, ky, 1.8);
            draw_line_width(kx, ky - 12, kx, ky + 12, 1.8);
            gpu_set_blendmode(0);
        }
    }

    // 最后一颗星命中后的整体余韵
    var last_hit = 13 * 0.045 + 0.34;
    if (_t > last_hit)
    {
        var lp = clamp((_t - last_hit) / max(1 - last_hit, 0.01), 0, 1);
        gpu_set_blendmode(1);
        draw_set_alpha(_a * (1 - lp) * 0.4);
        draw_set_color(pale);
        draw_ellipse(_tx - 90 - lp * 150, gy - 24 - lp * 20, _tx + 90 + lp * 150, gy + 28 + lp * 24, true);
        gpu_set_blendmode(0);
        fx_afterglow_embers(_tx, gy, _t, 16, 300, gold, _a * (1 - lp * 0.5));
    }
    
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星幕：身后垂下的星光幕帘与脚下的队伍光环（常驻）
function fx_chen_star_curtain(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 222, 150);

    var gy = min(_y + 150, room_height - 330);
    var breathe = 0.5 + 0.5 * sin(_time * 1.1);
    var live = _a * (0.7 + breathe * 0.2 + _pulse * 0.5);
    var top = _y - 300;

    gpu_set_blendmode(1);

    // ---- 幕帘：十条竖直光丝，随时间轻轻摆动 ----
    for (var th = 0; th < 10; th++)
    {
        var base_x = _x + (th - 4.5) * 30;
        var sway = sin(_time * 1.4 + th * 0.9) * 8;
        var len = 240 + 30 * sin(th * 1.7 + _time * 0.8);
        var prev_x = base_x;
        var prev_y = top;

        for (var k = 1; k <= 8; k++)
        {
            var ku = k / 8;
            var px = base_x + sway * ku * ku;
            var py = top + len * ku;
            draw_set_alpha(live * (0.34 - 0.26 * ku));
            draw_set_color((th mod 3 == 0) ? pale : blue);
            draw_line_width(prev_x, prev_y, px, py, 2.2 - ku * 1.2);
            prev_x = px;
            prev_y = py;
        }

        // 光丝上的星点
        var star_u = frac(_time * 0.25 + th * 0.137);
        var sx = base_x + sway * star_u * star_u;
        var sy = top + len * star_u;
        var tw = 0.5 + 0.5 * abs(sin(_time * 3 + th * 2.1));
        draw_set_alpha(live * 0.85 * tw * (1 - star_u * 0.6));
        draw_set_color((th mod 4 == 0) ? gold : pale);
        draw_circle(sx, sy, 1.6 + tw, false);
    }

    // ---- 脚下队伍光环 ----
    draw_set_alpha(live * 0.3);
    draw_set_color(blue);
    draw_ellipse(_x - 200, gy - 34, _x + 200, gy + 40, true);
    draw_set_alpha(live * 0.16);
    draw_set_color(pale);
    draw_ellipse(_x - 150, gy - 24, _x + 150, gy + 28, true);

    for (var ray = 0; ray < 10; ray++)
    {
        var ra = ray * 36 + _time * 10;
        var r0 = 150 + _pulse * 20;
        draw_set_alpha(live * 0.32);
        draw_set_color(blue);
        draw_line_width(_x + lengthdir_x(r0 * 0.7, ra), gy + lengthdir_y(r0 * 0.7 * 0.17, ra),
            _x + lengthdir_x(r0 * 1.25, ra), gy + lengthdir_y(r0 * 1.25 * 0.17, ra), 1.6);
    }

    // ---- 幕顶的星冠 ----
    for (var cr = 0; cr < 7; cr++)
    {
        var ca = -150 + cr * 20;
        var cxp = _x + lengthdir_x(150, ca);
        var cyp = top + 10 + lengthdir_y(150 * 0.22, ca);
        var ctw = 0.5 + 0.5 * abs(sin(_time * 2.2 + cr * 1.3));
        draw_set_alpha(live * (0.5 + 0.4 * ctw));
        draw_set_color((cr mod 3 == 0) ? gold : pale);
        draw_circle(cxp, cyp, 2 + ctw * 1.6, false);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 寿星：一颗大星自天而降落在友方头顶，十二盏寿灯环绕周身并点亮
function fx_chen_longevity_star(_tx, _ty, _t, _a)
{
    var gold = make_color_rgb(255, 214, 130);
    var pale = make_color_rgb(238, 250, 255);
    var gy = min(_ty + 150, room_height - 330);

    var fall = clamp(_t / 0.4, 0, 1);
    var fall_e = fall * fall * (3 - 2 * fall);
    var lamps = clamp((_t - 0.35) / 0.35, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var sx = _tx;
    var sy = lerp(_ty - 420, _ty - 170, fall_e);
    var sr = 26 * (0.5 + 0.5 * fall_e);

    gpu_set_blendmode(1);

    // ---- 大星：八道星芒 + 菱形弧边黄星 ----
    for (var r = 0; r < 8; r++)
    {
        var ra = _t * 120 + r * 45;
        var rl = (r mod 2 == 0) ? sr * 2.4 : sr * 1.3;
        draw_set_alpha(live * 0.85);
        draw_set_color((r mod 2 == 0) ? gold : pale);
        draw_line_width(sx, sy, sx + lengthdir_x(rl, ra), sy + lengthdir_y(rl, ra), 2.4);
    }
    fx_star_shape(sx, sy, sr * 1.9, _t * 80, make_color_rgb(255, 214, 110), live * 0.95);
    fx_star_shape(sx, sy, sr * 0.95, _t * 80, make_color_rgb(255, 246, 200), live);

    // ---- 船底座亮星：以老人星为中心投影，大星就是寿星本身 ----
    var car = fx_star_project("canopus", sx, sy, 150, 95.988, -52.696);
    fx_star_draw_chart(car, _t * 6, live * 0.8, gold, pale, pale, 1.2, 2.0, clamp((_t - 0.3) / 0.4, 0, 1));

    // ---- 落下的光幕 ----
    if (fall < 1)
    {
        draw_set_alpha(live * 0.25 * (1 - fall));
        draw_set_color(gold);
        draw_line_width(sx - 20, sy - 160, sx, sy, 10);
        draw_set_alpha(live * 0.5 * (1 - fall));
        draw_set_color(pale);
        draw_line_width(sx - 6, sy - 120, sx, sy, 3);
    }

    // ---- 十二盏寿灯：绕身一圈依次点亮 ----
    if (lamps > 0)
    {
        for (var l = 0; l < 12; l++)
        {
            var lit = clamp(lamps * 12 - l, 0, 1);
            if (lit <= 0) continue;

            var la = l * 30 + _t * 40;
            var lx = _tx + lengthdir_x(92, la);
            var ly = _ty - 60 + lengthdir_y(92 * 0.36, la);
            var near = 0.5 + 0.5 * sin(degtorad(la));

            draw_set_alpha(live * 0.35 * lit);
            draw_set_color(gold);
            draw_circle(lx, ly, 9 * (0.6 + 0.4 * near), false);
            draw_set_alpha(live * 0.95 * lit);
            draw_set_color(pale);
            draw_circle(lx, ly, 2.4 * (0.7 + 0.5 * near), false);

            var la2 = la + 30;
            draw_set_alpha(live * 0.3 * lit);
            draw_set_color(gold);
            draw_line_width(lx, ly, _tx + lengthdir_x(92, la2), _ty - 60 + lengthdir_y(92 * 0.36, la2), 1.2);
        }

        draw_set_alpha(live * 0.4 * lamps);
        draw_set_color(gold);
        draw_ellipse(_tx - 80, gy - 22, _tx + 80, gy + 26, true);
    }

    // ---- 上升的金色光尘 ----
    for (var m = 0; m < 12; m++)
    {
        var mp = frac(_t * 1.2 + m * 0.137);
        var ma = m * 30 + _t * 50;
        draw_set_alpha(live * sin(mp * pi) * 0.75);
        draw_set_color((m mod 2 == 0) ? gold : pale);
        draw_circle(_tx + lengthdir_x(70, ma), gy - mp * 190, 1.6 + (m mod 2), false);
    }

    gpu_set_blendmode(0);

    fx_glow(sx, sy, sr * 2.6, gold, live * 0.4);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 参商：参、商两颗星绕目标对向运行，一条星光锁链把它们和目标捆在一起并向后拖拽
function fx_chen_shen_shang(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(58, 100, 190);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gy = min(_ty + 150, room_height - 330);

    var form = clamp(_t / 0.3, 0, 1);
    var pull = clamp((_t - 0.3) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var cy = _ty - 50;
    var R = 120 * (1 - pull * 0.3);

    gpu_set_blendmode(1);

    // ---- 参宿与心宿：两组真实星宫隔着目标对望 ----
    var ori2 = fx_star_project("orion", _tx - 150, cy - 46, 84);
    fx_star_draw_chart(ori2, _t * 6, live * form, blue, pale, pale, 1.4, 2.4, form);
    var hrt2 = fx_star_project("heart", _tx + 150, cy - 46, 62);
    fx_star_draw_chart(hrt2, _t * 6, live * form, blue, gold, gold, 1.4, 2.6, form);

    // ---- 锁链：分别从参宿四与心宿二连到目标身上 ----
    for (var s = 0; s < 2; s++)
    {
        var sx = (s == 0) ? ori2.x[0] : hrt2.x[1];
        var sy = (s == 0) ? ori2.y[0] : hrt2.y[1];
        var col = (s == 0) ? pale : gold;

        var links = 9;
        var prev_x = sx;
        var prev_y = sy;
        for (var l = 1; l <= links; l++)
        {
            var lu = l / links;
            var lx = lerp(sx, _tx, lu) + sin(lu * pi) * 18 * (s == 0 ? 1 : -1);
            var ly = lerp(sy, cy, lu);
            if (l mod 2 == 1)
            {
                draw_set_alpha(live * 0.75 * form);
                draw_set_color(col);
                draw_line_width(prev_x, prev_y, lx, ly, 2.4);
            }
            prev_x = lx;
            prev_y = ly;
        }
    }

    // ---- 捆住目标的光环 ----
    draw_set_alpha(live * 0.5 * form);
    draw_set_color(blue);
    draw_ellipse(_tx - 70, cy - 26, _tx + 70, cy + 26, true);
    draw_set_alpha(live * 0.25 * form);
    draw_set_color(pale);
    draw_ellipse(_tx - 54, cy - 18, _tx + 54, cy + 18, true);

    // ---- 向后拖拽的方向纹 ----
    if (pull > 0)
    {
        for (var c = 0; c < 4; c++)
        {
            var cp = frac(pull * 2 + c * 0.25);
            var cxp = _tx + 70 + cp * 120;
            var cyp = gy - 20;
            draw_set_alpha(live * (1 - cp) * 0.6);
            draw_set_color(pale);
            draw_line_width(cxp, cyp - 12, cxp + 14, cyp, 2);
            draw_line_width(cxp + 14, cyp, cxp, cyp + 12, 2);
        }

        draw_set_alpha(live * (1 - pull) * 0.3);
        draw_set_color(deep);
        draw_ellipse(_tx - 60, gy - 12, _tx + 200, gy + 18, false);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 杓端：北斗七星的勺形在施法者头顶亮起，勺尖射出一道贯穿长空的光枪
function fx_chen_dipper_strike(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(56, 104, 196);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 222, 150);

    var form = clamp(_t / 0.3, 0, 1);
    var fire = clamp((_t - 0.3) / 0.2, 0, 1);
    var hit_at = chen_hit_time("chen_dipper_strike");
    var hit = clamp((_t - hit_at) / (1 - hit_at), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    // 北斗七星的真实星位（勺形，北在上、东在左）
    var ox = _sx + 20;
    var oy = _sy - 190;
    var dip2 = fx_star_project("dipper", ox, oy, 170);

    gpu_set_blendmode(1);

    // ---- 勺形星群：真实星位 + 勺形连线 ----
    for (var i = 0; i < 7; i++)
    {
        var lit = clamp(form * 7 - i, 0, 1);
        if (lit <= 0) continue;

        var px = dip2.x[i];
        var py = dip2.y[i];

        if (i > 0)
        {
            draw_set_alpha(live * 0.4 * lit);
            draw_set_color(blue);
            draw_line_width(dip2.x[i - 1], dip2.y[i - 1], px, py, 1.6);
        }

        // 勺口闭合：天权连回天枢
        if (i == 3)
        {
            draw_set_alpha(live * 0.4 * lit);
            draw_set_color(blue);
            draw_line_width(dip2.x[3], dip2.y[3], dip2.x[0], dip2.y[0], 1.6);
        }

        var tw = 0.6 + 0.4 * sin(_t * 20 + i * 1.9);
        draw_set_alpha(live * 0.45 * lit);
        draw_set_color(blue);
        draw_circle(px, py, 11 * tw, false);
        fx_star_shape(px, py, (i == 6) ? 13 : 10, _t * 60 + i * 20, make_color_rgb(255, 214, 110), live * 0.95 * lit);
        fx_star_shape(px, py, (i == 6) ? 7 : 5, _t * 60 + i * 20, make_color_rgb(255, 246, 200), live * lit);
    }

    // ---- 勺尖射出的光枪 ----
    if (fire > 0)
    {
        var tip_x = dip2.x[6];
        var tip_y = dip2.y[6];
        var hx = lerp(tip_x, _tx, fire);
        var hy = lerp(tip_y, _ty - 20, fire);
        var thin = 1 - hit * 0.7;

        draw_set_alpha(live * 0.18);
        draw_set_color(deep);
        draw_line_width(tip_x, tip_y, hx, hy, 30 * thin);
        draw_set_alpha(live * 0.4);
        draw_set_color(blue);
        draw_line_width(tip_x, tip_y, hx, hy, 14 * thin);
        draw_set_alpha(live * 0.75);
        draw_set_color(pale);
        draw_line_width(tip_x, tip_y, hx, hy, 5 * thin);
        draw_set_alpha(live * 0.95);
        draw_set_color(c_white);
        draw_line_width(tip_x, tip_y, hx, hy, 1.8 * thin);

        var dir = point_direction(tip_x, tip_y, _tx, _ty - 20);
        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_triangle(hx + lengthdir_x(26, dir), hy + lengthdir_y(26, dir),
            hx + lengthdir_x(10, dir - 120), hy + lengthdir_y(10, dir - 120),
            hx + lengthdir_x(10, dir + 120), hy + lengthdir_y(10, dir + 120), false);
    }

    // ---- 命中 ----
    if (hit > 0)
    {
        var hl = 1 - hit;
        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(_tx, _ty - 20, 46 * hl + 6, false);

        for (var sp = 0; sp < 12; sp++)
        {
            var sa = sp * 30 + 11;
            var sd = 18 + hit * (46 + (sp mod 3) * 16);
            draw_set_alpha(live * hl * 0.8);
            draw_set_color((sp mod 3 == 0) ? gold : pale);
            draw_circle(_tx + lengthdir_x(sd, sa), _ty - 20 + lengthdir_y(sd * 0.7, sa), 1.6 + (sp mod 2), false);
        }
    }

    gpu_set_blendmode(0);

    if (hit > 0) fx_rays(_tx, _ty - 20, 8, 10, 50 + hit * 90, _t * 160, pale, live * (1 - hit) * 0.85, 2.2);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 贯索：一条星光锁链绕目标缠两圈，随后猛地收紧并向外崩开
function fx_chen_star_chain(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 222, 150);

    var wind = clamp(_t / 0.45, 0, 1);
    var snap = clamp((_t - 0.5) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _ty - 60;
    var rr = 130 * (1 - snap * 0.55) + snap * 60;

    gpu_set_blendmode(1);

    // ---- 锁链：螺旋缠绕两圈 ----
    var links = 26;
    var prev_x = 0;
    var prev_y = 0;
    for (var i = 0; i <= links; i++)
    {
        var u = (i / links) * wind;
        var ang = u * 720 + _t * 60;
        var px = _tx + lengthdir_x(rr, ang);
        var py = cy + lengthdir_y(rr * 0.36, ang) - (u - 0.5) * 90;

        if (i > 0 && i mod 2 == 1)
        {
            draw_set_alpha(live * 0.35);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, px, py, 6);
            draw_set_alpha(live * 0.9);
            draw_set_color((i mod 4 == 1) ? gold : pale);
            draw_line_width(prev_x, prev_y, px, py, 2);
        }
        prev_x = px;
        prev_y = py;
    }

    // ---- 贯索九星：真实环形星位 ----
    var cor = fx_star_project("corona", _tx, cy, rr);
    fx_star_draw_chart(cor, _t * 6, live * wind, blue, pale, gold, 2.0, 2.4, wind);

    // ---- 收紧瞬间的崩裂光 ----
    if (snap > 0)
    {
        for (var r = 0; r < 10; r++)
        {
            var ra = r * 36 + 9;
            var r0 = 40 + snap * 40;
            var r1 = 70 + snap * 90;
            draw_set_alpha(live * (1 - snap) * 0.8);
            draw_set_color(pale);
            draw_line_width(_tx + lengthdir_x(r0, ra), cy + lengthdir_y(r0 * 0.6, ra),
                _tx + lengthdir_x(r1, ra), cy + lengthdir_y(r1 * 0.6, ra), 2);
        }
    }

    gpu_set_blendmode(0);

    if (snap > 0) fx_ring(_tx, cy, 70 + snap * 90, (70 + snap * 90) * 0.36, blue, live * (1 - snap) * 0.8, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 垒壁阵：物理与魔法两层星砖在身前依次砌起，最后合拢成一道弧形壁垒
function fx_chen_star_wall(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gy = min(_y + 150, room_height - 330);

    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    // 外层物理（金）、内层魔法（蓝）
    for (var row = 0; row < 2; row++)
    {
        var rr = 130 - row * 34;
        var col = (row == 0) ? gold : blue;

        for (var i = 0; i < 7; i++)
        {
            var lit = clamp((_t - 0.05 - i * 0.06 - row * 0.08) / 0.14, 0, 1);
            if (lit <= 0) continue;

            var a = -160 + i * 23;
            var px = _x + lengthdir_x(rr, a);
            var py = gy - 40 + lengthdir_y(rr * 0.30, a) - row * 4;
            var slide = (1 - lit) * 60;
            var w = 26;
            var h = 64 - row * 10;

            var x1 = px - w; var y1 = py - slide;
            var x2 = px + w; var y2 = py - slide;
            var x3 = px + w - 8; var y3 = py - h - slide;
            var x4 = px - w + 8; var y4 = py - h - slide;

            draw_set_alpha(live * (0.22 + 0.3 * lit));
            draw_set_color(col);
            draw_triangle(x1, y1, x2, y2, x3, y3, false);
            draw_triangle(x1, y1, x3, y3, x4, y4, false);

            draw_set_alpha(live * (0.5 + 0.4 * lit));
            draw_set_color(pale);
            draw_line_width(x1, y1, x2, y2, 2);
            draw_line_width(x2, y2, x3, y3, 1.6);
            draw_line_width(x3, y3, x4, y4, 1.6);
            draw_line_width(x4, y4, x1, y1, 1.6);

            // 砖面上的星纹
            draw_set_alpha(live * lit * 0.7);
            draw_set_color(pale);
            draw_line_width(px - 8, py - h * 0.5 - slide, px + 8, py - h * 0.5 - slide, 1.4);
            draw_line_width(px, py - h * 0.5 - 8 - slide, px, py - h * 0.5 + 8 - slide, 1.4);
        }
    }

    // ---- 垒壁阵的真实星链：室宿与壁宿连成折线，悬在壁垒上方 ----
    var wall = fx_star_project("wall", _x, gy - 230, 170);
    fx_star_draw_chart(wall, _t * 6, live * 0.9, blue, pale, gold, 1.6, 2.6, clamp(_t / 0.4, 0, 1));
    for (var wt = 0; wt < wall.count; wt++)
    {
        draw_set_alpha(live * 0.22);
        draw_set_color(blue);
        draw_line_width(wall.x[wt], wall.y[wt], wall.x[wt], gy - 70, 1.2);
    }

    // 合拢时的锁光
    var lock = clamp((_t - 0.6) / 0.25, 0, 1);
    if (lock > 0)
    {
        draw_set_alpha(live * (1 - lock) * 0.7);
        draw_set_color(pale);
        draw_line_width(_x - 130, gy - 100, _x + 130, gy - 100, 3);
        draw_set_alpha(live * (1 - lock) * 0.4);
        draw_set_color(blue);
        draw_line_width(_x - 150, gy - 70, _x + 150, gy - 70, 10);
    }

    gpu_set_blendmode(0);

    if (lock > 0) fx_ring(_x, gy, 130 + lock * 40, (130 + lock * 40) * 0.30, gold, live * (1 - lock) * 0.7, 3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 天辐：一轮辐条光轮在施法者身后展开，辐条向四周射出
function fx_chen_celestial_wheel(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var open = clamp(_t / 0.3, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var cy = _y - 80;
    var R = 150 * open_e;
    var rot = _t * 60;

    gpu_set_blendmode(1);

    // 轮辋：双环 + 刻度
    draw_set_alpha(live * 0.4);
    draw_set_color(blue);
    draw_circle(_x, cy, R, true);
    draw_set_alpha(live * 0.24);
    draw_set_color(pale);
    draw_circle(_x, cy, R * 0.78, true);

    for (var tk = 0; tk < 24; tk++)
    {
        var ta = rot * 0.4 + tk * 15;
        var tr = (tk mod 4 == 0) ? 0.86 : 0.93;
        draw_set_alpha(live * 0.5);
        draw_set_color((tk mod 4 == 0) ? gold : pale);
        draw_line_width(_x + lengthdir_x(R * tr, ta), cy + lengthdir_y(R * tr, ta),
            _x + lengthdir_x(R, ta), cy + lengthdir_y(R, ta), 1.6);
    }

    // 辐条：八道，向外延伸并带流动光点
    for (var sp = 0; sp < 8; sp++)
    {
        var sa = rot + sp * 45;
        var s0 = R * 0.18;
        var s1 = R * (1.0 + 0.25 * abs(sin(_t * 6 + sp)));
        draw_set_alpha(live * 0.3);
        draw_set_color(blue);
        draw_line_width(_x + lengthdir_x(s0, sa), cy + lengthdir_y(s0, sa),
            _x + lengthdir_x(s1, sa), cy + lengthdir_y(s1, sa), 6);
        draw_set_alpha(live * 0.8);
        draw_set_color(pale);
        draw_line_width(_x + lengthdir_x(s0, sa), cy + lengthdir_y(s0, sa),
            _x + lengthdir_x(s1, sa), cy + lengthdir_y(s1, sa), 1.8);

        var su = frac(_t * 1.6 + sp * 0.125);
        draw_set_alpha(live * 0.9);
        draw_set_color(gold);
        draw_circle(_x + lengthdir_x(lerp(s0, s1, su), sa), cy + lengthdir_y(lerp(s0, s1, su), sa), 2.4, false);
    }

    // 轮心：轸宿（天辐）四星的真实星位
    var zh = fx_star_project("zhen", _x, cy, R * 0.30);
    fx_star_draw_chart(zh, _t * 6, live, blue, pale, gold, 1.4, 2.2, open_e);

    gpu_set_blendmode(0);

    fx_glow(_x, cy, R * 0.5, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 天辐：友方身上升起的力量与魔力符文
function fx_chen_power_glyph(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var gold = make_color_rgb(255, 214, 130);
    var pale = make_color_rgb(238, 250, 255);

    var open = clamp(_t / 0.25, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 150 - open * 20;

    gpu_set_blendmode(1);

    // 三层向上的箭纹
    for (var c = 0; c < 3; c++)
    {
        var cp = frac(_t * 1.4 + c * 0.33);
        var cyy = cy + 26 - cp * 52;
        draw_set_alpha(live * sin(cp * pi) * 0.85);
        draw_set_color((c == 1) ? gold : pale);
        draw_line_width(_x - 16, cyy + 10, _x, cyy, 2.4);
        draw_line_width(_x, cyy, _x + 16, cyy + 10, 2.4);
    }

    // 符文底座
    draw_set_alpha(live * 0.5 * open);
    draw_set_color(blue);
    draw_ellipse(_x - 34, cy + 30, _x + 34, cy + 44, true);
    draw_set_alpha(live * 0.9 * open);
    draw_set_color(gold);
    draw_line_width(_x - 12, cy - 14, _x + 12, cy - 14, 1.8);
    draw_line_width(_x, cy - 26, _x, cy - 2, 1.8);
    draw_circle(_x, cy - 14, 3, false);

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 40 * open, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 弧弓：一张星弓在身前拉开，光矢离弦命中后震碎目标的护甲片
function fx_chen_bow(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var form = clamp(_t / 0.25, 0, 1);
    var draw_back = clamp((_t - 0.2) / 0.2, 0, 1);
    var fly = clamp((_t - 0.42) / 0.18, 0, 1);
    var hit_at = chen_hit_time("chen_bow");
    var hit = clamp((_t - hit_at) / (1 - hit_at), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var ox = _sx + 50;
    var oy = _sy - 70;
    var dir = point_direction(ox, oy, _tx, _ty - 20);
    var perp = dir + 90;
    var bow_r = 70 * form;

    gpu_set_blendmode(1);

    // ---- 弓臂 ----
    for (var k = 0; k < 12; k++)
    {
        var u0 = k / 12 - 0.5;
        var u1 = (k + 1) / 12 - 0.5;
        var a0 = perp + u0 * 110;
        var a1 = perp + u1 * 110;
        var bulge0 = bow_r * (1 - 4 * u0 * u0 * 0.6);
        var bulge1 = bow_r * (1 - 4 * u1 * u1 * 0.6);
        var x0 = ox + lengthdir_x(bulge0, a0) - lengthdir_x(bow_r, dir) * 0.4;
        var y0 = oy + lengthdir_y(bulge0, a0) - lengthdir_y(bow_r, dir) * 0.4;
        var x1 = ox + lengthdir_x(bulge1, a1) - lengthdir_x(bow_r, dir) * 0.4;
        var y1 = oy + lengthdir_y(bulge1, a1) - lengthdir_y(bow_r, dir) * 0.4;

        var thick = 3.4 - abs(u0) * 3.6;
        draw_set_alpha(live * 0.4);
        draw_set_color(blue);
        draw_line_width(x0, y0, x1, y1, thick + 4);
        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_line_width(x0, y0, x1, y1, max(1, thick));
    }

    // ---- 弧矢的真实星位：天狼星为箭簇，弧矢一、二、三为弓臂 ----
    var hs = fx_star_project("hushi", ox, oy, bow_r * 1.7);
    fx_star_draw_chart(hs, _t * 6, live * form, blue, pale, gold, 1.4, 2.2, form);

    // ---- 弓弦 ----
    var nock = draw_back * 34;
    var nx = ox - lengthdir_x(nock, dir);
    var ny = oy - lengthdir_y(nock, dir);
    var tip_up_x = ox + lengthdir_x(bow_r, perp) - lengthdir_x(bow_r, dir) * 0.4;
    var tip_up_y = oy + lengthdir_y(bow_r, perp) - lengthdir_y(bow_r, dir) * 0.4;
    var tip_dn_x = ox - lengthdir_x(bow_r, perp) - lengthdir_x(bow_r, dir) * 0.4;
    var tip_dn_y = oy - lengthdir_y(bow_r, perp) - lengthdir_y(bow_r, dir) * 0.4;

    draw_set_alpha(live * 0.8 * form);
    draw_set_color(pale);
    draw_line_width(tip_up_x, tip_up_y, nx, ny, 1.4);
    draw_line_width(tip_dn_x, tip_dn_y, nx, ny, 1.4);

    if (fly <= 0)
    {
        // 搭在弦上的光矢
        var ax = nx + lengthdir_x(70, dir);
        var ay = ny + lengthdir_y(70, dir);
        draw_set_alpha(live * 0.9);
        draw_set_color(gold);
        draw_line_width(nx, ny, ax, ay, 2.2);
        draw_triangle(ax + lengthdir_x(14, dir), ay + lengthdir_y(14, dir),
            ax + lengthdir_x(4, dir - 130), ay + lengthdir_y(4, dir - 130),
            ax + lengthdir_x(4, dir + 130), ay + lengthdir_y(4, dir + 130), false);
    }
    else
    {
        // 离弦的光矢
        var ax2 = lerp(ox, _tx, fly);
        var ay2 = lerp(oy, _ty - 20, fly);
        var tail_x = ax2 - lengthdir_x(90, dir);
        var tail_y = ay2 - lengthdir_y(90, dir);

        draw_set_alpha(live * 0.2);
        draw_set_color(deep);
        draw_line_width(tail_x, tail_y, ax2, ay2, 14);
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(tail_x, tail_y, ax2, ay2, 6);
        draw_set_alpha(live * 0.95);
        draw_set_color(pale);
        draw_line_width(ax2 - lengthdir_x(60, dir), ay2 - lengthdir_y(60, dir), ax2, ay2, 2);
        draw_triangle(ax2 + lengthdir_x(20, dir), ay2 + lengthdir_y(20, dir),
            ax2 + lengthdir_x(6, dir - 130), ay2 + lengthdir_y(6, dir - 130),
            ax2 + lengthdir_x(6, dir + 130), ay2 + lengthdir_y(6, dir + 130), false);
    }

    // ---- 命中：护甲片崩碎 ----
    if (hit > 0)
    {
        var hl = 1 - hit;
        for (var sh = 0; sh < 9; sh++)
        {
            var sa = sh * 40 + 12;
            var sd = 24 + hit * (60 + (sh mod 3) * 26);
            var sx = _tx + lengthdir_x(sd, sa);
            var sy = _ty - 20 + lengthdir_y(sd * 0.7, sa) + hit * hit * 40;
            var rot = _t * 300 + sh * 40;

            draw_set_alpha(live * hl * 0.8);
            draw_set_color((sh mod 2 == 0) ? pale : blue);
            draw_triangle(sx + lengthdir_x(10, rot), sy + lengthdir_y(10, rot),
                sx + lengthdir_x(10, rot + 120), sy + lengthdir_y(10, rot + 120),
                sx + lengthdir_x(10, rot + 240), sy + lengthdir_y(10, rot + 240), false);
        }

        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(_tx, _ty - 20, 40 * hl + 6, false);
    }

    gpu_set_blendmode(0);

    if (hit > 0) fx_rays(_tx, _ty - 20, 8, 10, 44 + hit * 80, _t * 180, pale, live * (1 - hit) * 0.85, 2.2);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 真实星表（J2000，赤经/赤纬，单位：度）与星宫投影
// ============================================================

// 星官数据：ra/dec 为真实赤经赤纬，links 为连线（按星官实际连线关系）
function fx_star_catalog(_key)
{
    switch (_key)
    {
        // 北斗七星：天枢、天璇、天玑、天权、玉衡、开阳、摇光
        case "dipper":
            return {
                ra: [165.932, 165.460, 178.458, 183.857, 193.507, 200.981, 206.885],
                dec: [61.751, 56.382, 53.695, 57.033, 55.960, 54.925, 49.313],
                links: [[0, 1], [1, 2], [2, 3], [3, 0], [3, 4], [4, 5], [5, 6]]
            };

        // 参宿（猎户）：参宿四、五、一、二、三、六、七
        case "orion":
            return {
                ra: [88.793, 81.283, 85.190, 84.053, 83.002, 86.939, 78.634],
                dec: [7.407, 6.350, -1.943, -1.202, -0.299, -9.670, -8.202],
                links: [[0, 1], [0, 2], [1, 4], [2, 3], [3, 4], [2, 5], [4, 6], [5, 6]]
            };

        // 心宿（商）：心宿一、心宿二（心宿二为大火）、心宿三
        case "heart":
            return {
                ra: [245.297, 247.352, 248.971],
                dec: [-25.593, -26.432, -28.216],
                links: [[0, 1], [1, 2]]
            };

        // 紫微垣：勾陈一、北极二、北极一、勾陈四、紫微左垣五星、紫微右垣六星
        case "ziwei":
            return {
                ra: [37.954, 222.676, 230.182, 263.054, 231.232, 240.472, 245.998, 257.197, 263.044,
                     322.165, 319.645, 342.420, 332.714, 337.293, 333.758],
                dec: [89.264, 74.156, 71.834, 86.586, 58.966, 58.565, 61.514, 65.715, 55.175,
                      70.561, 62.586, 66.200, 58.201, 58.415, 56.627],
                links: [[0, 1], [1, 2], [0, 3], [4, 5], [5, 6], [6, 7], [7, 8],
                        [9, 10], [10, 11], [11, 12], [12, 13], [13, 14]]
            };

        // 贯索（北冕）：九星成环
        case "corona":
            return {
                ra: [233.232, 231.957, 233.672, 235.686, 237.399, 239.397, 240.362, 237.808, 240.361],
                dec: [31.359, 29.106, 26.715, 26.296, 26.068, 26.878, 29.851, 35.657, 33.304],
                links: [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [6, 8], [8, 7], [7, 0]]
            };

        // 垒壁阵：室宿三星 + 壁宿三星（营室与东壁连成一道折线）
        case "wall":
            return {
                ra: [346.190, 345.944, 3.309, 2.097, 17.433, 30.975],
                dec: [15.205, 28.083, 15.184, 29.090, 35.621, 42.330],
                links: [[0, 1], [1, 3], [3, 4], [4, 5], [0, 2]]
            };

        // 天辐所在的轸宿：四星成帆形
        case "zhen":
            return {
                ra: [183.952, 182.531, 187.466, 188.597],
                dec: [-17.542, -22.620, -16.516, -23.397],
                links: [[0, 1], [1, 3], [3, 2], [2, 0]]
            };

        // 弧矢（弧弓）：天狼星为箭簇，弧矢一、二、三为弓臂
        case "hushi":
            return {
                ra: [101.287, 107.098, 104.656, 111.024],
                dec: [-16.716, -26.393, -28.972, -29.303],
                links: [[0, 1], [1, 2], [2, 3]]
            };

        // 寿星（老人星）与船底座亮星
        case "canopus":
            return {
                ra: [95.988, 138.300, 125.628, 139.273, 160.739],
                dec: [-52.696, -69.717, -59.509, -59.275, -64.394],
                links: [[0, 2], [2, 1], [1, 3], [3, 4]]
            };

        // 黄道十二宫亮星
        case "zodiac":
            return {
                ra: [31.793, 68.980, 116.329, 124.129, 152.093, 201.298,
                     222.720, 247.352, 276.043, 326.760, 322.890, 30.512],
                dec: [23.463, 16.509, 28.026, 9.186, 11.967, -11.161,
                      -16.042, -26.432, -34.385, -16.127, -5.571, 2.764],
                links: [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6],
                        [6, 7], [7, 8], [8, 9], [9, 10], [10, 11], [11, 0]]
            };

        // 昴宿：七姊妹星团（昴宿六、昴宿七、昴宿一、昴宿四、昴宿五、昴宿二、昴宿增十二）
        case "pleiades":
            return {
                ra: [56.871, 57.291, 56.219, 56.457, 56.582, 56.302, 57.295],
                dec: [24.105, 24.053, 24.105, 24.368, 23.948, 24.467, 24.137],
                links: [[0, 4], [4, 2], [2, 3], [3, 1], [1, 6], [6, 0], [3, 5], [5, 2]]
            };

        // 白虎七宿：奎、娄、胃、昴、毕、觜、参的距星
        case "baihu":
            return {
                ra: [14.301, 28.660, 40.864, 56.218, 67.154, 83.784, 85.190],
                dec: [23.417, 20.808, 27.708, 24.105, 19.180, 9.934, -1.943],
                links: [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6]]
            };
    }

    return { ra: [0], dec: [0], links: [] };
}

// 把一组真实星位投影到屏幕：以星群平均方向（或指定的 _center_ra/_center_dec）为切点做球面投影，
// 北在上、东在左（与肉眼仰望一致）。返回 { x, y, links, count }
function fx_star_project(_key, _cx, _cy, _scale, _center_ra = -1, _center_dec = 0)
{
    var cat = fx_star_catalog(_key);
    var n = array_length(cat.ra);

    var sx = 0;
    var sy = 0;
    var sz = 0;

    if (_center_ra >= 0)
    {
        var ca0 = degtorad(_center_ra);
        var cd0 = degtorad(_center_dec);
        sx = cos(cd0) * cos(ca0);
        sy = cos(cd0) * sin(ca0);
        sz = sin(cd0);
    }
    else
    {
        for (var i = 0; i < n; i++)
        {
            var a = degtorad(cat.ra[i]);
            var d = degtorad(cat.dec[i]);
            sx += cos(d) * cos(a);
            sy += cos(d) * sin(a);
            sz += sin(d);
        }

        var len = sqrt(sx * sx + sy * sy + sz * sz);
        if (len < 0.0001) len = 1;
        sx /= len;
        sy /= len;
        sz /= len;
    }

    var ca = arctan2(sy, sx);
    var cd = arcsin(clamp(sz, -1, 1));
    var ex = -sin(ca);
    var ey = cos(ca);
    var nx = -sin(cd) * cos(ca);
    var ny = -sin(cd) * sin(ca);
    var nz = cos(cd);

    var px = [];
    var py = [];
    var max_ext = 0.0001;

    for (var j = 0; j < n; j++)
    {
        var a2 = degtorad(cat.ra[j]);
        var d2 = degtorad(cat.dec[j]);
        var vx = cos(d2) * cos(a2);
        var vy = cos(d2) * sin(a2);
        var vz = sin(d2);
        var denom = vx * sx + vy * sy + vz * sz;
        if (denom < 0.0001) denom = 0.0001;

        var tx = (vx * ex + vy * ey) / denom;
        var ty = (vx * nx + vy * ny + vz * nz) / denom;

        px[j] = -tx;
        py[j] = ty;
        max_ext = max(max_ext, max(abs(tx), abs(ty)));
    }

    var ox = [];
    var oy = [];
    for (var k = 0; k < n; k++)
    {
        ox[k] = _cx + (px[k] / max_ext) * _scale;
        oy[k] = _cy - (py[k] / max_ext) * _scale;
    }

    return { x: ox, y: oy, links: cat.links, count: n };
}

// 菱形带弧度的星：四角星，尖端之间的边向内凹成弧
function fx_star_shape(_x, _y, _r, _rot, _col, _a)
{
    var steps = 32;

    draw_set_alpha(_a);
    draw_set_color(_col);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex(_x, _y);
    for (var i = 0; i <= steps; i++)
    {
        var ang = i * (360 / steps);
        var rr = _r * (1 - 0.72 * abs(sin(degtorad(ang) * 2)));
        draw_vertex(_x + lengthdir_x(rr, ang + _rot), _y + lengthdir_y(rr, ang + _rot));
    }
    draw_primitive_end();
}

// 绘制一张投影后的星图：连线 + 逐颗闪烁的菱形弧边黄星（调用方需已开启加法混合）
function fx_star_draw_chart(_chart, _time, _a, _col_line, _col_star, _col_bright, _line_w, _star_r, _reveal)
{
    var n = _chart.count;
    var lk = array_length(_chart.links);
    var star_gold = make_color_rgb(255, 214, 110);
    var star_pale = make_color_rgb(255, 246, 200);

    for (var l = 0; l < lk; l++)
    {
        var ia = _chart.links[l][0];
        var ib = _chart.links[l][1];
        var lit = clamp(_reveal * (lk + 2) - l, 0, 1);
        if (lit <= 0) continue;

        draw_set_alpha(_a * 0.45 * lit);
        draw_set_color(_col_line);
        draw_line_width(_chart.x[ia], _chart.y[ia],
            lerp(_chart.x[ia], _chart.x[ib], lit), lerp(_chart.y[ia], _chart.y[ib], lit), _line_w);
    }

    for (var i = 0; i < n; i++)
    {
        var lit2 = clamp(_reveal * (n + 2) - i, 0, 1);
        if (lit2 <= 0) continue;

        var tw = 0.55 + 0.45 * abs(sin(_time * 2.2 + i * 1.7));
        var sxp = _chart.x[i];
        var syp = _chart.y[i];

        // 柔光
        draw_set_alpha(_a * 0.3 * lit2 * tw);
        draw_set_color(_col_star);
        draw_circle(sxp, syp, _star_r * 2.4 * tw, false);

        // 菱形带弧度的黄星：外层金黄、内层亮黄白
        fx_star_shape(sxp, syp, _star_r * (2.4 + 1.2 * tw) * lit2, _time * 18, star_gold, _a * 0.95 * lit2);
        fx_star_shape(sxp, syp, _star_r * (1.2 + 0.6 * tw) * lit2, _time * 18, star_pale, _a * lit2);
    }
}

// ============================================================
// 尘 131~140 的演出
// ============================================================

// 昴宿：七姊妹星团在施法者头顶亮起，并向下射出一束星针
function fx_chen_pleiades(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var form = clamp(_t / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.25, 0, 1);
    var live = _a * fade;
    var cy = _y - 210;

    gpu_set_blendmode(1);

    // 昴宿星团：真实七姊妹星位
    var pl = fx_star_project("pleiades", _x, cy, 100);
    fx_star_draw_chart(pl, _t * 6, live * form, blue, pale, gold, 1.4, 2.6, form);

    // 星团周围的蓝雾
    for (var g = 0; g < 4; g++)
    {
        draw_set_alpha(live * 0.07 * form);
        draw_set_color(blue);
        draw_circle(_x, cy, 66 + g * 24, false);
    }

    // 向下投射的星针束
    for (var n = 0; n < 7; n++)
    {
        var nu = clamp((_t - 0.3 - n * 0.05) / 0.3, 0, 1);
        if (nu <= 0) continue;

        var nx0 = pl.x[n];
        var ny0 = pl.y[n];
        var ang = point_direction(nx0, ny0, _x + 300, _y + 40);
        var nx1 = nx0 + lengthdir_x(280 * nu, ang);
        var ny1 = ny0 + lengthdir_y(280 * nu, ang);

        draw_set_alpha(live * 0.3 * (1 - nu * 0.5));
        draw_set_color(blue);
        draw_line_width(nx0, ny0, nx1, ny1, 6);
        draw_set_alpha(live * 0.9 * (1 - nu * 0.5));
        draw_set_color(gold2);
        draw_line_width(nx0, ny0, nx1, ny1, 2);
        fx_star_shape(nx1, ny1, 8, _t * 300 + n * 40, gold, live * (1 - nu * 0.5));
    }

    gpu_set_blendmode(0);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 昴宿的星针：一根星针自高空斜刺进目标并钉在身上
function fx_chen_star_needle(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var fly = clamp(_t / 0.4, 0, 1);
    var fly_e = fly * fly;
    var hit_at = chen_hit_time("chen_star_needle");
    var hit = clamp((_t - hit_at) / (1 - hit_at), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var ex = _tx;
    var ey = _ty - 20;
    var sx0 = ex - 220;
    var sy0 = ey - 420;
    var dir = point_direction(sx0, sy0, ex, ey);

    gpu_set_blendmode(1);

    if (fly < 1)
    {
        var hx = lerp(sx0, ex, fly_e);
        var hy = lerp(sy0, ey, fly_e);

        draw_set_alpha(live * 0.3);
        draw_set_color(blue);
        draw_line_width(hx - lengthdir_x(130, dir), hy - lengthdir_y(130, dir), hx, hy, 9);
        draw_set_alpha(live * 0.9);
        draw_set_color(gold2);
        draw_line_width(hx - lengthdir_x(100, dir), hy - lengthdir_y(100, dir), hx, hy, 2.6);
        fx_star_shape(hx, hy, 10, _t * 300, gold, live * 0.95);
    }
    else
    {
        var hl = 1 - hit;
        draw_set_alpha(live * hl * 0.8);
        draw_set_color(gold2);
        draw_line_width(ex - lengthdir_x(80 * hl, dir), ey - lengthdir_y(80 * hl, dir), ex, ey, 2.6);
        fx_star_shape(ex, ey, 11 * hl + 3, _t * 200, gold, live * hl);
        draw_set_alpha(live * hl * 0.5);
        draw_set_color(pale);
        draw_circle(ex, ey, 28 * hl + 5, false);
    }

    gpu_set_blendmode(0);

    if (fly >= 1) fx_sparks(ex, ey, 10, 2.1, hit, 10, 80, blue, pale, live, 2.6);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 白虎七宿：七宿距星连成一道白虎星链，随后三道爪痕撕开目标
function fx_chen_white_tiger(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(120, 196, 255);
    var deep = make_color_rgb(58, 100, 190);
    var pale = make_color_rgb(240, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gy = min(_ty + 150, room_height - 330);

    var form = clamp(_t / 0.35, 0, 1);
    var claw = clamp((_t - 0.4) / 0.3, 0, 1);
    var after_at = chen_hit_time("chen_white_tiger");
    var after = clamp((_t - after_at) / (1 - after_at), 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;

    var ox = _sx + 10;
    var oy = _sy - 240;

    // 起势：星链亮起前先压暗环境
    if (form < 1) fx_stage_dim(ox, oy, 180, live * (1 - form) * 0.8);

    gpu_set_blendmode(1);

    // ---- 七宿星链：奎娄胃昴毕觜参 ----
    var bh = fx_star_project("baihu", ox, oy, 190);
    fx_star_draw_chart(bh, _t * 6, live * form, blue, pale, gold, 1.6, 3.0, form);

    // 星链投下的虎纹光幕
    for (var k = 0; k < 6; k++)
    {
        var ku = k / 5;
        var kx = lerp(bh.x[0], bh.x[6], ku);
        var ky = lerp(bh.y[0], bh.y[6], ku);
        draw_set_alpha(live * 0.2 * form * (1 - claw));
        draw_set_color(pale);
        draw_line_width(kx, ky, _tx, _ty - 20, 2);
    }

    // ---- 三道爪痕 ----
    if (claw > 0)
    {
        var cl = 1 - after;
        for (var c = 0; c < 3; c++)
        {
            var off = (c - 1) * 36;
            var x0 = _tx - 130 + off * 0.4;
            var y0 = _ty - 140 + off;
            var x1 = lerp(x0, _tx + 130 + off * 0.4, claw);
            var y1 = lerp(y0, _ty + 96 + off, claw);

            draw_set_alpha(live * cl * 0.3);
            draw_set_color(deep);
            draw_line_width(x0, y0, x1, y1, 28);
            draw_set_alpha(live * cl * 0.6);
            draw_set_color(blue);
            draw_line_width(x0, y0, x1, y1, 13);
            draw_set_alpha(live * cl * 0.95);
            draw_set_color(pale);
            draw_line_width(x0, y0, x1, y1, 4);

            for (var sp = 0; sp < 8; sp++)
            {
                var su = frac(sp * 0.13 + _t * 1.2);
                var sxp = lerp(x0, _tx + 130 + off * 0.4, su);
                var syp = lerp(y0, _ty + 96 + off, su);
                fx_star_shape(sxp + sin(sp * 2.3) * 22, syp + cos(sp * 1.7) * 22, 5 + (sp mod 3) * 2,
                    _t * 240 + sp * 30, gold, live * cl * 0.85);
            }
        }
    }

    gpu_set_blendmode(0);

    if (claw > 0)
    {
        fx_ring(_tx, gy, 70 + after * 200, (70 + after * 200) * 0.28, blue, live * (1 - after) * 0.8, 3);
        fx_sparks(_tx, _ty - 20, 18, 2.9, after, 20, 160, blue, pale, live, 3.4);

        // 余韵：爪痕撕开后地面升起余烬
        fx_afterglow_embers(_tx, gy, _t, 16, 240, gold, live * (1 - after * 0.5));
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 炫技：前冲的星屑残影 + 身前的护甲星盾 + 头顶星冠
function fx_chen_showmanship(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var dash = clamp(_t / 0.35, 0, 1);
    var dash_e = 1 - sqr(1 - dash);
    var shield = clamp((_t - 0.3) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 60;

    gpu_set_blendmode(1);

    // ---- 前冲残影：五道逐渐淡出的身形剪影 ----
    for (var g = 0; g < 5; g++)
    {
        var gu = g / 5;
        var gx = _x - 160 * (1 - dash_e) * (1 - gu);
        var galpha = live * 0.32 * (1 - gu) * (1 - dash_e * 0.6);
        draw_set_alpha(galpha);
        draw_set_color(blue);
        draw_ellipse(gx - 26, cy - 70, gx + 26, cy + 70, false);
        draw_set_alpha(galpha * 1.6);
        draw_set_color(pale);
        draw_line_width(gx, cy - 70, gx, cy + 70, 2);
    }

    // ---- 冲刺拖尾的光丝 ----
    for (var s = 0; s < 10; s++)
    {
        var su = frac(s * 0.137 + _t * 1.5);
        var sx = _x - 180 * (1 - dash_e) - su * 90;
        var sy = cy - 80 + s * 17;
        draw_set_alpha(live * 0.5 * (1 - su) * (1 - dash_e * 0.7));
        draw_set_color((s mod 3 == 0) ? gold : pale);
        draw_line_width(sx, sy, sx - 40, sy, 1.6);
    }

    // ---- 护甲星盾：双层六边形 + 中央星 ----
    if (shield > 0)
    {
        var r = 48 * shield;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 60 + e * 60;
            var a1 = _t * 60 + (e + 1) * 60;
            var b0 = -_t * 40 + e * 60;
            var b1 = -_t * 40 + (e + 1) * 60;
            draw_set_alpha(live * 0.85 * shield);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(r, a0), cy + lengthdir_y(r, a0),
                _x + lengthdir_x(r, a1), cy + lengthdir_y(r, a1), 2.2);
            draw_set_alpha(live * 0.5 * shield);
            draw_set_color(blue);
            draw_line_width(_x + lengthdir_x(r * 0.62, b0), cy + lengthdir_y(r * 0.62, b0),
                _x + lengthdir_x(r * 0.62, b1), cy + lengthdir_y(r * 0.62, b1), 1.6);
        }
        fx_star_shape(_x, cy, 13 * shield, _t * 90, gold, live * 0.95);

        // ---- 头顶星冠 ----
        var crown_y = _y - 150;
        for (var c = 0; c < 5; c++)
        {
            var ca = -90 + (c - 2) * 26;
            var cl = 28 * shield;
            draw_set_alpha(live * 0.85 * shield);
            draw_set_color(gold);
            draw_line_width(_x + lengthdir_x(22, ca), crown_y + lengthdir_y(22, ca),
                _x + lengthdir_x(22 + cl, ca), crown_y + lengthdir_y(22 + cl, ca), 2.2);
            fx_star_shape(_x + lengthdir_x(22 + cl, ca), crown_y + lengthdir_y(22 + cl, ca),
                5, _t * 120, gold2, live * shield);
        }
    }

    gpu_set_blendmode(0);

    if (shield > 0) fx_glow(_x, cy, 74 * shield, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星灭：目标头顶的一颗星被掐灭，暗环向内收拢，星辉碎成暗屑
function fx_chen_star_extinguish(_tx, _ty, _t, _a)
{
    var violet = make_color_rgb(120, 110, 220);
    var deep = make_color_rgb(40, 36, 96);
    var pale = make_color_rgb(214, 216, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var form = clamp(_t / 0.25, 0, 1);
    var choke_at = chen_hit_time("chen_star_extinguish");
    var choke = clamp((_t - 0.25) / max(choke_at - 0.25, 0.01), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _ty - 190;

    gpu_set_blendmode(1);

    // ---- 被掐灭的星：亮度随 choke 归零 ----
    var bright = form * (1 - choke);
    if (bright > 0)
    {
        fx_star_shape(_tx, cy, 28 * bright + 4, _t * 60, gold, live * bright);
        fx_star_shape(_tx, cy, 15 * bright + 2, _t * 60, gold2, live * bright);
    }

    // ---- 暗环：两道向内收拢的环 ----
    for (var r = 0; r < 2; r++)
    {
        var rr = lerp(130 - r * 30, 16 + r * 8, choke);
        draw_set_alpha(live * 0.55 * form);
        draw_set_color((r == 0) ? violet : deep);
        draw_circle(_tx, cy, rr, true);
        draw_circle(_tx, cy, rr - 2, true);
    }

    // ---- 收拢的光丝：八道向星心聚拢 ----
    for (var k = 0; k < 8; k++)
    {
        var ka = k * 45 + _t * 80;
        var k0 = lerp(120, 22, choke);
        var k1 = lerp(76, 6, choke);
        draw_set_alpha(live * 0.5 * form * (1 - choke * 0.5));
        draw_set_color(pale);
        draw_line_width(_tx + lengthdir_x(k0, ka), cy + lengthdir_y(k0, ka),
            _tx + lengthdir_x(k1, ka), cy + lengthdir_y(k1, ka), 1.6);
    }

    // ---- 熄灭后下沉的暗屑 ----
    if (choke > 0)
    {
        for (var d = 0; d < 12; d++)
        {
            var du = frac(d * 0.137 + _t * 0.9);
            var dx = _tx + sin(d * 2.3) * (20 + du * 60);
            var dy = cy + du * 190;
            draw_set_alpha(live * 0.6 * (1 - du));
            draw_set_color(deep);
            draw_circle(dx, dy, 3 + (d mod 3), false);
        }

        draw_set_alpha(live * 0.2 * choke);
        draw_set_color(deep);
        draw_ellipse(_tx - 60, _ty - 130, _tx + 60, _ty + 60, false);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星稀：友方滑向另一位置，拖着稀疏的星屑轨迹，随后两点魔力星芒升起
function fx_chen_sparse_star(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var slide = clamp(_t / 0.4, 0, 1);
    var slide_e = slide * slide * (3 - 2 * slide);
    var mana = clamp((_t - 0.35) / 0.4, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _ty - 60;

    gpu_set_blendmode(1);

    // ---- 滑行轨迹：稀疏的星屑 + 两道细光 ----
    for (var s = 0; s < 14; s++)
    {
        var su = (s / 14) * slide_e;
        var sx = lerp(_sx, _tx, su) + sin(s * 2.3) * 14;
        var sy = lerp(_sy - 60, cy, su) + cos(s * 1.7) * 14;
        var tw = 0.5 + 0.5 * abs(sin(_t * 12 + s * 2.1));
        fx_star_shape(sx, sy, 3 + (s mod 3) * 2.5, _t * 150 + s * 30,
            (s mod 4 == 0) ? gold : gold2, live * 0.8 * tw * (1 - su * 0.3));
    }

    draw_set_alpha(live * 0.3 * slide_e);
    draw_set_color(blue);
    draw_line_width(_sx, _sy - 60, _tx, cy, 10);
    draw_set_alpha(live * 0.7 * slide_e);
    draw_set_color(pale);
    draw_line_width(_sx, _sy - 60, _tx, cy, 2);

    // ---- 落位光圈 ----
    draw_set_alpha(live * 0.5 * slide_e);
    draw_set_color(blue);
    draw_ellipse(_tx - 60, cy + 70, _tx + 60, cy + 100, true);

    // ---- 两点魔力星芒升起 ----
    for (var m = 0; m < 2; m++)
    {
        var mu = clamp((mana - m * 0.25) / 0.75, 0, 1);
        if (mu <= 0) continue;
        var mx = _tx + (m == 0 ? -26 : 26) + sin(mu * pi) * 10;
        var my = cy + 40 - mu * 150;
        fx_star_shape(mx, my, 10 + 4 * sin(mu * pi), _t * 200 + m * 90, gold, live * 0.95);
        fx_star_shape(mx, my, 5 + 2 * sin(mu * pi), _t * 200 + m * 90, gold2, live);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 136：自己滑向另一位置，同时一颗繁星飞入抽牌堆
function fx_chen_self_mark(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var slide = clamp(_t / 0.35, 0, 1);
    var fly = clamp((_t - 0.25) / 0.5, 0, 1);
    var fly_e = fly * fly * (3 - 2 * fly);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 60;

    // 牌堆位置
    var deck_x = room_width * 0.10;
    var deck_y = room_height * 0.80;
    if (instance_exists(obj_hand_controller))
    {
        deck_x = obj_hand_controller.deck_pile_x;
        deck_y = obj_hand_controller.deck_pile_y;
    }

    gpu_set_blendmode(1);

    // ---- 滑行残影 ----
    for (var g = 0; g < 4; g++)
    {
        var gu = g / 4;
        var gx = _x - 130 * (1 - slide) * (1 - gu);
        draw_set_alpha(live * 0.3 * (1 - gu) * (1 - slide * 0.6));
        draw_set_color(blue);
        draw_ellipse(gx - 24, cy - 66, gx + 24, cy + 66, false);
    }

    // ---- 繁星：从头顶飞向抽牌堆 ----
    if (fly > 0)
    {
        var sx = _x;
        var sy = _y - 190;
        var cx = (sx + deck_x) * 0.5;
        var cy2 = min(sy, deck_y) - 120;
        var mx = lerp(lerp(sx, cx, fly_e), lerp(cx, deck_x, fly_e), fly_e);
        var my = lerp(lerp(sy, cy2, fly_e), lerp(cy2, deck_y, fly_e), fly_e);

        var prev_x = mx;
        var prev_y = my;
        for (var t = 1; t <= 8; t++)
        {
            var tu = clamp(fly_e - t * 0.04, 0, 1);
            var tx2 = lerp(lerp(sx, cx, tu), lerp(cx, deck_x, tu), tu);
            var ty2 = lerp(lerp(sy, cy2, tu), lerp(cy2, deck_y, tu), tu);
            draw_set_alpha(live * 0.6 * (1 - t / 8));
            draw_set_color(gold);
            draw_line_width(prev_x, prev_y, tx2, ty2, 4 - t * 0.4);
            prev_x = tx2;
            prev_y = ty2;
        }

        fx_star_shape(mx, my, 18, _t * 240, gold, live * 0.95);
        fx_star_shape(mx, my, 9, _t * 240, gold2, live);

        if (fly >= 1)
        {
            var ip = clamp((_t - 0.75) / 0.25, 0, 1);
            draw_set_alpha(live * (1 - ip) * 0.6);
            draw_set_color(gold2);
            draw_circle(deck_x, deck_y, 20 + ip * 30, true);
        }
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 司怪：一只星光之眼在目标头顶睁开，审视后落下裁决光束
function fx_chen_judge_eye(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(58, 100, 190);
    var pale = make_color_rgb(238, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var open = clamp(_t / 0.35, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var judge_at = chen_hit_time("chen_judge_eye");
    var judge = clamp((_t - 0.4) / max(judge_at - 0.4, 0.01), 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var ey = _ty - 200;

    gpu_set_blendmode(1);

    // ---- 眼睑：上下两道弧线张开 ----
    var w = 100 * open_e;
    var h = 48 * open_e;
    for (var side = -1; side <= 1; side += 2)
    {
        var prev_x = _tx - w;
        var prev_y = ey;
        for (var k = 1; k <= 14; k++)
        {
            var ku = k / 14;
            var px = _tx - w + ku * w * 2;
            var py = ey + side * h * sin(ku * pi);
            draw_set_alpha(live * 0.4);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, px, py, 7);
            draw_set_alpha(live * 0.9);
            draw_set_color(pale);
            draw_line_width(prev_x, prev_y, px, py, 2.2);
            prev_x = px;
            prev_y = py;
        }
    }

    // ---- 眼白、虹膜与瞳 ----
    if (open_e > 0.1)
    {
        draw_set_alpha(live * 0.14);
        draw_set_color(blue);
        draw_ellipse(_tx - w, ey - h, _tx + w, ey + h, false);

        var iris = 28 * open_e;
        draw_set_alpha(live * 0.5);
        draw_set_color(gold);
        draw_circle(_tx, ey, iris, true);
        draw_circle(_tx, ey, iris - 3, true);

        for (var t = 0; t < 12; t++)
        {
            var ta = t * 30 + _t * 60;
            draw_set_alpha(live * 0.6);
            draw_set_color(gold2);
            draw_line_width(_tx + lengthdir_x(iris * 0.45, ta), ey + lengthdir_y(iris * 0.45, ta),
                _tx + lengthdir_x(iris, ta), ey + lengthdir_y(iris, ta), 1.4);
        }

        draw_set_alpha(live * 0.9);
        draw_set_color(deep);
        draw_circle(_tx, ey, iris * 0.38, false);
        fx_star_shape(_tx, ey, 8, _t * 90, gold2, live);
    }

    // ---- 裁决光束：自瞳孔垂直落下 ----
    if (judge > 0)
    {
        var jy = lerp(ey, _ty + 20, judge);
        draw_set_alpha(live * 0.2);
        draw_set_color(deep);
        draw_line_width(_tx, ey, _tx, jy, 36);
        draw_set_alpha(live * 0.5);
        draw_set_color(blue);
        draw_line_width(_tx, ey, _tx, jy, 15);
        draw_set_alpha(live * 0.9);
        draw_set_color(pale);
        draw_line_width(_tx, ey, _tx, jy, 4);

        if (judge >= 1)
        {
            var ip = clamp((_t - 0.7) / 0.3, 0, 1);
            draw_set_alpha(live * (1 - ip) * 0.5);
            draw_set_color(pale);
            draw_circle(_tx, _ty - 10, 48 * (1 - ip) + 8, false);
        }
    }

    gpu_set_blendmode(0);

    if (judge >= 1)
    {
        var ip2 = clamp((_t - 0.7) / 0.3, 0, 1);
        fx_rays(_tx, _ty - 10, 8, 10, 48 + ip2 * 80, _t * 160, pale, live * (1 - ip2) * 0.85, 2.2);
        fx_sparks(_tx, _ty - 10, 14, 2.2, ip2, 14, 120, blue, pale, live, 3);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 我真好看：身前展开一面星光镜，镜中映出星辉，五点魔力星芒与一张牌影升起
function fx_chen_pretty(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var open = clamp(_t / 0.3, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var mx = _x + 80;
    var my = _y - 70;

    gpu_set_blendmode(1);

    // ---- 镜框：椭圆双环 ----
    var rw = 48 * open_e;
    var rh = 68 * open_e;
    draw_set_alpha(live * 0.12);
    draw_set_color(blue);
    draw_ellipse(mx - rw, my - rh, mx + rw, my + rh, false);
    draw_set_alpha(live * 0.8);
    draw_set_color(gold);
    draw_ellipse(mx - rw, my - rh, mx + rw, my + rh, true);
    draw_ellipse(mx - rw + 4, my - rh + 4, mx + rw - 4, my + rh - 4, true);

    // 镜面高光
    draw_set_alpha(live * 0.5);
    draw_set_color(pale);
    draw_line_width(mx - rw * 0.55, my - rh * 0.55, mx - rw * 0.2, my - rh * 0.75, 2.4);
    draw_line_width(mx - rw * 0.65, my - rh * 0.3, mx - rw * 0.35, my - rh * 0.5, 1.6);

    // 镜中星辉
    fx_star_shape(mx, my, 20 * open_e, _t * 90, gold, live * 0.9);
    fx_star_shape(mx, my, 10 * open_e, _t * 90, gold2, live);

    // ---- 五点魔力星芒：自镜面升起，绕身一周 ----
    for (var m = 0; m < 5; m++)
    {
        var mu = clamp((_t - 0.25 - m * 0.07) / 0.5, 0, 1);
        if (mu <= 0) continue;

        var ma = m * 72 + mu * 200;
        var mr = 74 * (1 - mu * 0.5);
        var px = _x + lengthdir_x(mr, ma);
        var py = _y - 60 + lengthdir_y(mr * 0.6, ma) - mu * 60;
        fx_star_shape(px, py, 9 + 4 * sin(mu * pi), _t * 200 + m * 50, gold, live * 0.95);
        fx_star_shape(px, py, 4.5 + 2 * sin(mu * pi), _t * 200 + m * 50, gold2, live);
    }

    gpu_set_blendmode(0);

    // ---- 抽到的牌影 ----
    var card_u = clamp((_t - 0.45) / 0.4, 0, 1);
    if (card_u > 0)
    {
        fx_card_ghost(_x - 60, _y - 110 - card_u * 40, 60, 84, -8 + card_u * 6, gold, live * card_u);
    }

    fx_glow(mx, my, 84 * open_e, blue, live * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 天河渡：一条星河自施法者流向友方，末端凝成护盾；伤害分担用一条暗线连回施法者
function fx_chen_milky_way(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 190, 255);
    var deep = make_color_rgb(58, 100, 190);
    var pale = make_color_rgb(238, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var flow = clamp(_t / 0.45, 0, 1);
    var shield = clamp((_t - 0.35) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var ax = _sx + 20;
    var ay = _sy - 120;
    var bx = _tx - 20;
    var by = _ty - 70;
    var cx = (ax + bx) * 0.5;
    var cy = min(ay, by) - 150;

    gpu_set_blendmode(1);

    // ---- 星河：宽光带 ----
    var segs = 28;
    var prev_x = ax;
    var prev_y = ay;
    for (var s = 1; s <= segs; s++)
    {
        var u = (s / segs) * flow;
        var px = lerp(lerp(ax, cx, u), lerp(cx, bx, u), u);
        var py = lerp(lerp(ay, cy, u), lerp(cy, by, u), u);
        var band = 0.5 + 0.5 * sin(u * pi);

        draw_set_alpha(live * (0.14 + 0.16 * band));
        draw_set_color(deep);
        draw_line_width(prev_x, prev_y, px, py, 50 * band + 12);
        draw_set_alpha(live * (0.3 + 0.3 * band));
        draw_set_color(blue);
        draw_line_width(prev_x, prev_y, px, py, 22 * band + 4);
        draw_set_alpha(live * 0.6);
        draw_set_color(pale);
        draw_line_width(prev_x, prev_y, px, py, 2);

        prev_x = px;
        prev_y = py;
    }

    // 星河里的星尘：沿带分布并流动
    for (var d = 0; d < 26; d++)
    {
        var du = frac(d * 0.039 + _t * 0.6);
        if (du > flow) continue;

        var dpx = lerp(lerp(ax, cx, du), lerp(cx, bx, du), du);
        var dpy = lerp(lerp(ay, cy, du), lerp(cy, by, du), du);
        var spread = sin(d * 2.3) * 22;
        var tw = 0.5 + 0.5 * abs(sin(_t * 8 + d * 1.9));
        fx_star_shape(dpx + spread, dpy + cos(d * 1.7) * 14, 3 + (d mod 3) * 2.5, _t * 120 + d * 20,
            (d mod 4 == 0) ? gold : gold2, live * 0.85 * tw);
    }

    // ---- 末端的护盾 ----
    if (shield > 0)
    {
        var r = 56 * shield;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 50 + e * 60;
            var a1 = _t * 50 + (e + 1) * 60;
            draw_set_alpha(live * 0.85 * shield);
            draw_set_color(pale);
            draw_line_width(bx + lengthdir_x(r, a0), by + lengthdir_y(r, a0),
                bx + lengthdir_x(r, a1), by + lengthdir_y(r, a1), 2.2);
        }
        draw_set_alpha(live * 0.4 * shield);
        draw_set_color(blue);
        draw_circle(bx, by, r * 0.7, true);
        fx_star_shape(bx, by, 13 * shield, _t * 90, gold, live * 0.9);
    }

    // ---- 分担伤害的暗线：自友方连回施法者 ----
    draw_set_alpha(live * 0.5 * shield);
    draw_set_color(deep);
    draw_line_width(bx, by + 30, _sx, _sy - 40, 3);
    for (var b = 0; b < 5; b++)
    {
        var bu = frac(_t * 1.2 + b * 0.2);
        draw_set_alpha(live * 0.8 * shield * sin(bu * pi));
        draw_set_color(pale);
        draw_circle(lerp(bx, _sx, bu), lerp(by + 30, _sy - 40, bu), 2.4, false);
    }

    gpu_set_blendmode(0);

    if (shield > 0) fx_glow(bx, by, 84 * shield, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 助星捷辰：五颗费用星辉自脚下升起，两张尘的牌影从星辉中飞出并被镀上 0 费金边
function fx_chen_assist_star(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);
    var gy = min(_y + 150, room_height - 330);

    var burst = clamp(_t / 0.3, 0, 1);
    var burst_e = burst * burst * (3 - 2 * burst);
    var cards = clamp((_t - 0.3) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    // ---- 脚下星环炸开 ----
    for (var r = 0; r < 3; r++)
    {
        var rr = (64 + r * 48) * burst_e;
        draw_set_alpha(live * (0.5 - r * 0.12) * (1 - cards * 0.5));
        draw_set_color((r == 1) ? make_color_rgb(238, 250, 255) : blue);
        draw_ellipse(_x - rr, gy - rr * 0.30, _x + rr, gy + rr * 0.30, true);
    }

    // ---- 五颗费用星辉：螺旋升起 ----
    for (var m = 0; m < 5; m++)
    {
        var mu = clamp((_t - m * 0.05) / 0.55, 0, 1);
        if (mu <= 0) continue;

        var me = mu * mu * (3 - 2 * mu);
        var ma = m * 72 + me * 300;
        var mr = 120 * (1 - me);
        var mx = _x + lengthdir_x(mr, ma);
        var my = gy - 20 - me * 220 + lengthdir_y(mr * 0.3, ma);

        draw_set_alpha(live * 0.35);
        draw_set_color(blue);
        draw_circle(mx, my, 14, false);
        fx_star_shape(mx, my, 12 + 4 * sin(mu * pi), _t * 180 + m * 60, gold, live * 0.95);
        fx_star_shape(mx, my, 6 + 2 * sin(mu * pi), _t * 180 + m * 60, gold2, live);
    }

    gpu_set_blendmode(0);

    // ---- 两张被镀金的牌影 ----
    if (cards > 0)
    {
        for (var c = 0; c < 2; c++)
        {
            var side = (c == 0) ? -1 : 1;
            var ce = cards * cards * (3 - 2 * cards);
            var gx = _x + side * (30 + ce * 96);
            var gyy = _y - 110 - ce * 30;
            fx_card_ghost(gx, gyy, 62, 86, side * (10 + ce * 8), gold, live * (0.5 + 0.4 * ce));

            gpu_set_blendmode(1);
            draw_set_alpha(live * 0.8 * ce);
            draw_set_color(gold2);
            draw_circle(gx, gyy - 44, 9, true);
            draw_circle(gx, gyy - 44, 4, false);
            gpu_set_blendmode(0);
        }
    }

    fx_glow(_x, _y - 60, 96 * burst_e, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 尘 141~162 的演出
// ============================================================

// 夜星繁河：夜空中的星河汇入头顶的星灯，两张牌影与两点星光在灯中待命
function fx_chen_night_river(_x, _y, _t, _a)
{
    var blue = make_color_rgb(104, 180, 255);
    var deep = make_color_rgb(52, 96, 190);
    var pale = make_color_rgb(236, 248, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var gather = clamp(_t / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 200;

    gpu_set_blendmode(1);

    // 星河：从左上斜向汇入星灯
    var segs = 24;
    var prev_x = _x - 320;
    var prev_y = cy - 120;
    for (var s = 1; s <= segs; s++)
    {
        var u = (s / segs) * gather;
        var px = lerp(_x - 320, _x, u);
        var py = lerp(cy - 120, cy, u) - sin(u * pi) * 50;
        var band = 0.5 + 0.5 * sin(u * pi);
        draw_set_alpha(live * (0.12 + 0.18 * band));
        draw_set_color(deep);
        draw_line_width(prev_x, prev_y, px, py, 40 * band + 10);
        draw_set_alpha(live * (0.3 + 0.3 * band));
        draw_set_color(blue);
        draw_line_width(prev_x, prev_y, px, py, 16 * band + 3);
        prev_x = px;
        prev_y = py;
    }

    for (var d = 0; d < 20; d++)
    {
        var du = frac(d * 0.05 + _t * 0.7);
        if (du > gather) continue;
        var dx = lerp(_x - 320, _x, du) + sin(d * 2.3) * 18;
        var dy = lerp(cy - 120, cy, du) - sin(du * pi) * 50 + cos(d * 1.7) * 12;
        fx_star_shape(dx, dy, 3 + (d mod 3) * 2.5, _t * 130 + d * 20, (d mod 4 == 0) ? gold : gold2, live * 0.85);
    }

    // 星灯：六边形灯笼 + 两点星光
    var lamp = clamp((_t - 0.3) / 0.3, 0, 1);
    if (lamp > 0)
    {
        var r = 36 * lamp;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 30 + e * 60;
            var a1 = _t * 30 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * lamp);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(r, a0), cy + lengthdir_y(r, a0),
                _x + lengthdir_x(r, a1), cy + lengthdir_y(r, a1), 2);
        }
        draw_set_alpha(live * 0.15 * lamp);
        draw_set_color(blue);
        draw_circle(_x, cy, r * 0.8, false);
        fx_star_shape(_x - 12, cy, 9 * lamp, _t * 120, gold, live * 0.95);
        fx_star_shape(_x + 12, cy, 9 * lamp, _t * 120, gold2, live * 0.95);
    }

    gpu_set_blendmode(0);

    // 两张待命的牌影
    var card_u = clamp((_t - 0.4) / 0.35, 0, 1);
    if (card_u > 0)
    {
        for (var c = 0; c < 2; c++)
        {
            var side = (c == 0) ? -1 : 1;
            fx_card_ghost(_x + side * (40 + card_u * 30), cy + 60, 50, 70, side * 12, gold, live * card_u * 0.8);
        }
    }

    fx_glow(_x, cy, 74 * lamp, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 祈愿：一颗许愿星划过天际，落在身前展开成三道愿望之门
function fx_chen_wish_star(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var shoot = clamp(_t / 0.35, 0, 1);
    var doors = clamp((_t - 0.3) / 0.4, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 170;

    gpu_set_blendmode(1);

    // 划过的许愿星
    var sx = lerp(_x - 340, _x, shoot);
    var sy = lerp(cy - 190, cy, shoot) - sin(shoot * pi) * 40;
    if (shoot < 1)
    {
        var prev_x = sx;
        var prev_y = sy;
        for (var s = 1; s <= 10; s++)
        {
            var su = clamp(shoot - s * 0.04, 0, 1);
            var tx = lerp(_x - 340, _x, su);
            var ty = lerp(cy - 190, cy, su) - sin(su * pi) * 40;
            draw_set_alpha(live * 0.6 * (1 - s / 10));
            draw_set_color(gold);
            draw_line_width(prev_x, prev_y, tx, ty, 5 - s * 0.4);
            prev_x = tx;
            prev_y = ty;
        }
    }
    fx_star_shape(sx, sy, 20, _t * 180, gold, live * 0.95);
    fx_star_shape(sx, sy, 10, _t * 180, gold2, live);

    // 三道愿望之门
    if (doors > 0)
    {
        for (var d = 0; d < 3; d++)
        {
            var dx = _x + (d - 1) * 110;
            var dw = 34 * doors;
            var dh = 56 * doors;
            draw_set_alpha(live * 0.15 * doors);
            draw_set_color(blue);
            draw_rectangle(dx - dw, cy - dh, dx + dw, cy + dh, false);
            draw_set_alpha(live * 0.8 * doors);
            draw_set_color(pale);
            draw_line_width(dx - dw, cy - dh, dx - dw, cy + dh, 2);
            draw_line_width(dx + dw, cy - dh, dx + dw, cy + dh, 2);
            draw_line_width(dx - dw, cy - dh, dx + dw, cy - dh, 2);
            fx_star_shape(dx, cy, 12 * doors, _t * 120 + d * 40, gold, live * 0.9);
        }
    }

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 90 * doors, blue, live * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 超新星：星核坍缩后爆发，冲击环与碎片横扫目标，最后留下冻结冰棱
function fx_chen_supernova(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(120, 196, 255);
    var pale = make_color_rgb(240, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var collapse = clamp(_t / 0.3, 0, 1);
    var boom_at = chen_hit_time("chen_supernova");
    var boom = clamp((_t - boom_at) / 0.3, 0, 1);
    var freeze = clamp((_t - 0.55) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.15, 0, 1);
    var live = _a * fade;
    var gy = min(_ty + 150, room_height - 330);

    var cx = _tx;
    var cy = _ty - 40;

    // 起势：坍缩前先把周围压暗，爆发时反差更大
    if (collapse < 1) fx_stage_dim(cx, cy, 190, live * (1 - collapse) * 0.85);

    gpu_set_blendmode(1);

    // ---- 坍缩：向中心收缩的环与光点 ----
    if (boom <= 0)
    {
        for (var r = 0; r < 3; r++)
        {
            var cp = frac(collapse * 1.8 + r * 0.33);
            draw_set_alpha(live * 0.5 * (1 - cp));
            draw_set_color(blue);
            draw_circle(cx, cy, 130 * (1 - cp) + 6, true);
        }
        for (var m = 0; m < 16; m++)
        {
            var ma = m * 22.5 + collapse * 200;
            var md = 140 * (1 - collapse);
            fx_star_shape(cx + lengthdir_x(md, ma), cy + lengthdir_y(md, ma), 5, _t * 200, gold, live * 0.8);
        }
        fx_star_shape(cx, cy, 12 + collapse * 22, _t * 300, gold2, live);
    }
    else
    {
        // ---- 爆发：核心 + 放射光 + 碎片 ----
        var bl = 1 - boom * 0.6;
        draw_set_alpha(live * 0.5 * bl);
        draw_set_color(pale);
        draw_circle(cx, cy, 60 + boom * 170, false);

        for (var ray = 0; ray < 16; ray++)
        {
            var ra = ray * 22.5 + _t * 60;
            var r1 = (130 + boom * 280) * (0.6 + 0.4 * abs(sin(ray * 1.7)));
            draw_set_alpha(live * 0.8 * (1 - boom));
            draw_set_color((ray mod 2 == 0) ? gold : pale);
            draw_line_width(cx + lengthdir_x(20, ra), cy + lengthdir_y(20, ra),
                cx + lengthdir_x(r1, ra), cy + lengthdir_y(r1, ra), 3 - boom * 2);
        }

        for (var sh = 0; sh < 18; sh++)
        {
            var sa = sh * 20 + 7;
            var sd = 40 + boom * (150 + (sh mod 4) * 40);
            fx_star_shape(cx + lengthdir_x(sd, sa), cy + lengthdir_y(sd * 0.8, sa) + boom * boom * 60,
                6 + (sh mod 3) * 3, _t * 260 + sh * 30, (sh mod 2 == 0) ? gold : gold2, live * (1 - boom * 0.7));
        }
    }

    // ---- 冻结冰棱：六道冰棱锁住目标 ----
    if (freeze > 0)
    {
        var fl = 1 - freeze * 0.4;
        for (var i = 0; i < 6; i++)
        {
            var ia = i * 60 + 30;
            var ix = _tx + lengthdir_x(70 * freeze + 20, ia);
            var iy = _ty - 20 + lengthdir_y(70 * freeze * 0.5 + 10, ia);
            draw_set_alpha(live * 0.8 * fl);
            draw_set_color(pale);
            draw_triangle(ix - 6, iy + 16, ix + 6, iy + 16, ix, iy - 30 * freeze - 8, false);
        }
        draw_set_alpha(live * 0.5 * fl);
        draw_set_color(blue);
        draw_ellipse(_tx - 80, gy - 22, _tx + 80, gy + 26, true);
    }

    gpu_set_blendmode(0);

    if (boom > 0)
    {
        fx_ring(cx, gy, 80 + boom * 260, (80 + boom * 260) * 0.28, blue, live * (1 - boom) * 0.8, 3);
        fx_sparks(cx, cy, 22, 3.1, boom, 30, 220, blue, pale, live, 3.6);

        // 余韵：爆发后的残骸余烬缓慢上升
        fx_afterglow_embers(_tx, gy, _t, 20, 300, gold, live * (1 - boom * 0.6));
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 群星因你我而相连（常驻）：星链把尘与每名友方连在一起
function fx_chen_star_bond(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var breathe = 0.5 + 0.5 * sin(_time * 1.2);
    var live = _a * (0.7 + breathe * 0.2 + _pulse * 0.5);

    gpu_set_blendmode(1);

    if (instance_exists(obj_hand_controller))
    {
        for (var i = 0; i < array_length(obj_hand_controller.party_insts); i++)
        {
            var ally = obj_hand_controller.party_insts[i];
            if (!instance_exists(ally) || ally == obj_hand_controller.char_2) continue;
            if (!char_is_alive(ally)) continue;

            var ax = _x + 20;
            var ay = _y - 70;
            var bx = ally.x - 20;
            var by = ally.y - 70;
            var cx = (ax + bx) * 0.5;
            var cy = min(ay, by) - 90;

            var prev_x = ax;
            var prev_y = ay;
            for (var s = 1; s <= 18; s++)
            {
                var u = s / 18;
                var px = lerp(lerp(ax, cx, u), lerp(cx, bx, u), u);
                var py = lerp(lerp(ay, cy, u), lerp(cy, by, u), u);
                draw_set_alpha(live * 0.25);
                draw_set_color(blue);
                draw_line_width(prev_x, prev_y, px, py, 5);
                draw_set_alpha(live * 0.6);
                draw_set_color(pale);
                draw_line_width(prev_x, prev_y, px, py, 1.6);
                prev_x = px;
                prev_y = py;
            }

            for (var k = 0; k < 4; k++)
            {
                var ku = frac(_time * 0.35 + k * 0.25);
                var kx = lerp(lerp(ax, cx, ku), lerp(cx, bx, ku), ku);
                var ky = lerp(lerp(ay, cy, ku), lerp(cy, by, ku), ku);
                fx_star_shape(kx, ky, 5 + _pulse * 4, _time * 120 + k * 40, (k mod 2 == 0) ? gold : gold2, live * 0.9);
            }
        }
    }

    // 尘头顶的主星
    fx_star_shape(_x, _y - 190, 16 + _pulse * 8, _time * 40, gold, live * 0.9);
    fx_star_shape(_x, _y - 190, 8 + _pulse * 4, _time * 40, gold2, live);

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 长夜过后那一瞬明亮：地平线被晨光划开，所有友方沐浴在回复星雨中
function fx_chen_dawn(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(244, 250, 255);
    var gold = make_color_rgb(255, 220, 140);
    var gold2 = make_color_rgb(255, 246, 200);

    var dawn = clamp(_t / 0.4, 0, 1);
    var dawn_e = dawn * dawn * (3 - 2 * dawn);
    var rain = clamp((_t - 0.25) / 0.5, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var gy = min(_y + 150, room_height - 330);

    gpu_set_blendmode(1);

    // 晨光：自地平线向两侧展开的光带
    var half = 520 * dawn_e;
    draw_set_alpha(live * 0.18);
    draw_set_color(deep);
    draw_rectangle(_x - half, gy - 120, _x + half, gy, false);
    draw_set_alpha(live * 0.4);
    draw_set_color(gold);
    draw_line_width(_x - half, gy, _x + half, gy, 8);
    draw_set_alpha(live * 0.9);
    draw_set_color(pale);
    draw_line_width(_x - half, gy, _x + half, gy, 2.4);

    for (var r = 0; r < 12; r++)
    {
        var ru = frac(_t * 0.8 + r * 0.083);
        var rx = _x - half + ru * half * 2;
        draw_set_alpha(live * 0.3 * (1 - ru) * dawn_e);
        draw_set_color((r mod 2 == 0) ? gold : pale);
        draw_line_width(rx, gy, rx, gy - 60 - (r mod 3) * 40, 2);
    }

    // 回复星雨：落在每名友方身上
    if (instance_exists(obj_hand_controller))
    {
        for (var i = 0; i < array_length(obj_hand_controller.party_insts); i++)
        {
            var ally = obj_hand_controller.party_insts[i];
            if (!instance_exists(ally) || !char_is_alive(ally)) continue;

            for (var d = 0; d < 6; d++)
            {
                var du = frac(_t * 1.3 + d * 0.167 + i * 0.21);
                if (du > rain) continue;
                var dx = ally.x + (d - 2.5) * 22;
                var dy = ally.y - 220 + du * 220;
                fx_star_shape(dx, dy, 5 + (d mod 2) * 2, _t * 200 + d * 40,
                    (d mod 2 == 0) ? gold : gold2, live * 0.85 * (1 - du * 0.4));
            }

            var sh = clamp(rain * 1.4, 0, 1);
            if (sh > 0)
            {
                draw_set_alpha(live * 0.5 * sh);
                draw_set_color(blue);
                draw_ellipse(ally.x - 60, ally.y - 150, ally.x + 60, ally.y + 60, true);
            }
        }
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 故事的最开篇：一本星书在身前翻开，三颗星从书页中升起
function fx_chen_first_page(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var open = clamp(_t / 0.3, 0, 1);
    var open_e = open * open * (3 - 2 * open);
    var rise = clamp((_t - 0.3) / 0.5, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var bx = _x + 70;
    var by = _y - 30;

    gpu_set_blendmode(1);

    // 星书：两页对称展开
    var pw = 54 * open_e;
    var ph = 34 * open_e;
    for (var side = -1; side <= 1; side += 2)
    {
        var x1 = bx;
        var x2 = bx + side * pw;
        draw_set_alpha(live * 0.3);
        draw_set_color(blue);
        draw_triangle(x1, by - ph * 0.5, x2, by - ph, x2, by + ph, false);
        draw_triangle(x1, by - ph * 0.5, x2, by + ph, x1, by + ph * 0.5, false);
        draw_set_alpha(live * 0.85);
        draw_set_color(pale);
        draw_line_width(x1, by - ph * 0.5, x2, by - ph, 2);
        draw_line_width(x2, by - ph, x2, by + ph, 2);
        draw_line_width(x2, by + ph, x1, by + ph * 0.5, 2);

        for (var l = 0; l < 3; l++)
        {
            var ly = by - ph * 0.3 + l * ph * 0.3;
            draw_set_alpha(live * 0.5 * open_e);
            draw_set_color(gold);
            draw_line_width(bx + side * pw * 0.2, ly, bx + side * pw * 0.8, ly + side * 2, 1.4);
        }
    }

    // 三颗星从书页升起
    for (var s = 0; s < 3; s++)
    {
        var su = clamp((rise - s * 0.15) / 0.7, 0, 1);
        if (su <= 0) continue;
        var se = su * su * (3 - 2 * su);
        var sx = bx + (s - 1) * 30 + sin(se * pi) * 14;
        var sy = by - 20 - se * 150;
        fx_star_shape(sx, sy, 9 + 5 * sin(su * pi), _t * 180 + s * 60, gold, live * 0.95);
        fx_star_shape(sx, sy, 5 + 2 * sin(su * pi), _t * 180 + s * 60, gold2, live);
    }

    gpu_set_blendmode(0);

    fx_glow(bx, by, 74 * open_e, blue, live * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 群星回响（常驻）：同心回声环在尘身周层层荡开
function fx_chen_echo_rings(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var live = _a * (0.75 + _pulse * 0.5);
    var cy = _y - 60;

    gpu_set_blendmode(1);

    // 四道回声环：依次向外荡开
    for (var r = 0; r < 4; r++)
    {
        var rp = frac(_time * 0.3 + r * 0.25);
        var rr = 50 + rp * 130;
        draw_set_alpha(live * 0.5 * (1 - rp));
        draw_set_color((r mod 2 == 0) ? pale : blue);
        draw_ellipse(_x - rr, cy - rr * 0.36, _x + rr, cy + rr * 0.36, true);
    }

    // 环上的星点
    for (var s = 0; s < 6; s++)
    {
        var sa = _time * 40 + s * 60;
        var sr = 110;
        fx_star_shape(_x + lengthdir_x(sr, sa), cy + lengthdir_y(sr * 0.36, sa),
            5, _time * 100 + s * 30, gold, live * 0.85);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 我代表星空远航：所有手牌被繁星点亮，随后化作一艘星舟驶向牌堆，新的牌影被接回
function fx_chen_voyage(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var mark = clamp(_t / 0.3, 0, 1);
    var sail = clamp((_t - 0.3) / 0.4, 0, 1);
    var ret = clamp((_t - 0.6) / 0.4, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 100;

    gpu_set_blendmode(1);

    // 手牌被繁星点亮
    for (var c = 0; c < 6; c++)
    {
        var cx = _x + (c - 2.5) * 46;
        var cyy = cy + sin(c * 1.3) * 12;
        var lit = clamp(mark * 6 - c, 0, 1);
        if (lit <= 0) continue;

        draw_set_alpha(live * 0.6 * lit);
        draw_set_color(pale);
        draw_line_width(cx - 18, cyy - 26, cx + 18, cyy - 26, 1.6);
        draw_line_width(cx + 18, cyy - 26, cx + 18, cyy + 26, 1.6);
        draw_line_width(cx + 18, cyy + 26, cx - 18, cyy + 26, 1.6);
        draw_line_width(cx - 18, cyy + 26, cx - 18, cyy - 26, 1.6);
        fx_star_shape(cx, cyy, 10 * lit, _t * 150 + c * 40, gold, live * 0.95);
    }

    // 星舟：一道弧形光带驶向牌堆
    if (sail > 0)
    {
        var prev_x = _x + 200;
        var prev_y = cy - 60;
        for (var s = 1; s <= 18; s++)
        {
            var u = (s / 18) * sail;
            var px = lerp(_x + 200, _x - 300, u);
            var py = cy - 60 - sin(u * pi) * 80;
            draw_set_alpha(live * 0.3);
            draw_set_color(deep);
            draw_line_width(prev_x, prev_y, px, py, 26);
            draw_set_alpha(live * 0.7);
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, px, py, 8);
            draw_set_alpha(live * 0.9);
            draw_set_color(pale);
            draw_line_width(prev_x, prev_y, px, py, 2);
            prev_x = px;
            prev_y = py;
        }

        fx_star_shape(prev_x, prev_y, 16, _t * 200, gold, live * 0.95);
        fx_star_shape(prev_x, prev_y, 8, _t * 200, gold2, live);
    }

    gpu_set_blendmode(0);

    // 接回的新牌影
    if (ret > 0)
    {
        for (var n = 0; n < 4; n++)
        {
            var nu = clamp(ret - n * 0.12, 0, 1);
            if (nu <= 0) continue;
            var nx = _x - 120 + nu * 120;
            var ny = cy + 40 - sin(nu * pi) * 40;
            fx_card_ghost(nx, ny, 50, 70, -6 + n * 4, blue, live * nu * 0.8);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 此夜无人独行（常驻）：每名友方头顶悬一盏守夜灯，灯与灯之间连着细线；
// 受击时那盏灯亮起并落下一片护甲。体量小、不遮挡后场角色，也不再用通用光环/星轨
function fx_chen_night_dome(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var breathe = 0.5 + 0.5 * sin(_time * 1.0);
    var live = _a * (0.75 + breathe * 0.2 + _pulse * 0.5);

    // 队伍成员
    var members = [];
    if (instance_exists(obj_hand_controller))
    {
        for (var i = 0; i < array_length(obj_hand_controller.party_insts); i++)
        {
            var ally = obj_hand_controller.party_insts[i];
            if (instance_exists(ally) && char_is_alive(ally)) members[array_length(members)] = ally;
        }
    }

    gpu_set_blendmode(1);

    // ---- 灯与灯之间的细线 ----
    var prev_lx = 0;
    var prev_ly = 0;
    for (var m = 0; m < array_length(members); m++)
    {
        var mem = members[m];
        if (!instance_exists(mem)) continue;

        var lx = mem.x;
        var ly = mem.y - 210 + sin(_time * 1.3 + m * 1.7) * 5;
        if (m > 0)
        {
            draw_set_alpha(live * 0.22);
            draw_set_color(blue);
            draw_line_width(prev_lx, prev_ly, lx, ly, 1.4);
        }
        prev_lx = lx;
        prev_ly = ly;
    }

    // ---- 每盏守夜灯：小灯罩 + 提梁 + 灯芯星 + 微弱光晕 ----
    for (var m2 = 0; m2 < array_length(members); m2++)
    {
        var mem2 = members[m2];
        if (!instance_exists(mem2)) continue;

        var lx2 = mem2.x;
        var ly2 = mem2.y - 210 + sin(_time * 1.3 + m2 * 1.7) * 5;
        var flare = (m2 == 0) ? _pulse : _pulse * 0.4;

        // 灯罩：上窄下宽的小梯形
        draw_set_alpha(live * 0.35);
        draw_set_color(blue);
        draw_line_width(lx2 - 9, ly2 - 12, lx2 - 6, ly2 + 10, 2);
        draw_line_width(lx2 + 9, ly2 - 12, lx2 + 6, ly2 + 10, 2);
        draw_line_width(lx2 - 9, ly2 - 12, lx2 + 9, ly2 - 12, 2);
        draw_line_width(lx2 - 6, ly2 + 10, lx2 + 6, ly2 + 10, 2);

        // 提梁
        draw_set_alpha(live * 0.3);
        draw_set_color(pale);
        draw_line_width(lx2, ly2 - 12, lx2, ly2 - 22, 1.4);

        // 灯芯星
        fx_star_shape(lx2, ly2, 7 + flare * 7, _time * 60 + m2 * 40, gold, live * 0.95);
        fx_star_shape(lx2, ly2, 3.5 + flare * 3.5, _time * 60 + m2 * 40, gold2, live);

        // 光晕
        draw_set_alpha(live * (0.12 + flare * 0.3));
        draw_set_color(gold);
        draw_circle(lx2, ly2, 16 + flare * 14, false);

        // 受击时落下的护甲片
        if (flare > 0)
        {
            draw_set_alpha(live * flare * 0.5);
            draw_set_color(pale);
            draw_line_width(lx2 - 22, ly2 + 34, lx2 + 22, ly2 + 34, 2);
            draw_line_width(lx2 - 16, ly2 + 42, lx2 + 16, ly2 + 42, 1.6);
        }
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 群星！欢呼！喝彩！：数发星光烟花在头顶炸开，星光越多礼花越多
function fx_chen_cheer(_x, _y, _t, _a, _count)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(240, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);
    var pink = make_color_rgb(255, 150, 200);

    var n = clamp(_count, 2, 7);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 230;

    gpu_set_blendmode(1);

    for (var i = 0; i < n; i++)
    {
        var delay = i * 0.09;
        var u = clamp((_t - delay) / 0.45, 0, 1);
        if (u <= 0) continue;

        var fx0 = _x + (i - (n - 1) * 0.5) * 70;
        var fy0 = cy - (i mod 2) * 50;

        if (u < 0.3)
        {
            // 上升的引线
            var ru = u / 0.3;
            draw_set_alpha(live * 0.7);
            draw_set_color(gold2);
            draw_line_width(fx0, fy0 + 120 * (1 - ru), fx0, fy0 + 120 * (1 - ru) + 26, 2);
        }
        else
        {
            // 炸开的礼花
            var bu = (u - 0.3) / 0.7;
            var bl = 1 - bu;
            var col = (i mod 3 == 0) ? pink : ((i mod 3 == 1) ? gold : pale);

            draw_set_alpha(live * bl * 0.5);
            draw_set_color(col);
            draw_circle(fx0, fy0, 10 + bu * 26, false);

            for (var ray = 0; ray < 14; ray++)
            {
                var ra = ray * (360 / 14) + i * 17;
                var r0 = 16 + bu * 50;
                var r1 = 30 + bu * (90 + (ray mod 3) * 22);
                draw_set_alpha(live * bl * 0.85);
                draw_set_color((ray mod 2 == 0) ? col : gold2);
                draw_line_width(fx0 + lengthdir_x(r0, ra), fy0 + lengthdir_y(r0, ra),
                    fx0 + lengthdir_x(r1, ra), fy0 + lengthdir_y(r1, ra), 2.2 - bu * 1.4);
                fx_star_shape(fx0 + lengthdir_x(r1, ra), fy0 + lengthdir_y(r1, ra) + bu * bu * 40,
                    4 + (ray mod 2) * 2, _t * 200 + ray * 30, col, live * bl);
            }
        }
    }

    // 飘落的彩屑
    for (var c = 0; c < 16; c++)
    {
        var cu = frac(_t * 0.9 + c * 0.117);
        var cxp = _x + (frac(c * 0.37) - 0.5) * 520;
        var cyp = cy - 40 + cu * 260;
        draw_set_alpha(live * sin(cu * pi) * 0.8);
        draw_set_color((c mod 3 == 0) ? pink : ((c mod 3 == 1) ? gold : pale));
        draw_circle(cxp + sin(cu * 6 + c) * 10, cyp, 1.8 + (c mod 2), false);
    }

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 120, deep, live * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星河为你而来：一条旋臂星系自天而降，落在尘身上凝成护甲，再把护甲分给其他友方
function fx_chen_galaxy(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(240, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var fall = clamp(_t / 0.4, 0, 1);
    var fall_e = fall * fall * (3 - 2 * fall);
    var share = clamp((_t - 0.45) / 0.4, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = lerp(_y - 320, _y - 70, fall_e);

    gpu_set_blendmode(1);

    // 旋臂星系：四条旋臂
    for (var arm = 0; arm < 4; arm++)
    {
        var prev_x = _x;
        var prev_y = cy;
        for (var s = 1; s <= 20; s++)
        {
            var u = s / 20;
            var ang = arm * 90 + u * 300 + _t * 60;
            var rr = 20 + u * 130;
            var px = _x + lengthdir_x(rr, ang);
            var py = cy + lengthdir_y(rr * 0.42, ang);
            draw_set_alpha(live * 0.3 * (1 - u * 0.6));
            draw_set_color((arm mod 2 == 0) ? blue : deep);
            draw_line_width(prev_x, prev_y, px, py, 16 - u * 10);
            draw_set_alpha(live * 0.8 * (1 - u * 0.6));
            draw_set_color(pale);
            draw_line_width(prev_x, prev_y, px, py, 2);
            prev_x = px;
            prev_y = py;
        }
    }

    for (var d = 0; d < 24; d++)
    {
        var du = frac(d * 0.043);
        var dang = d * 47 + _t * 50 + du * 200;
        var dr = 24 + du * 130;
        var tw = 0.5 + 0.5 * abs(sin(_t * 8 + d * 1.9));
        fx_star_shape(_x + lengthdir_x(dr, dang), cy + lengthdir_y(dr * 0.42, dang),
            3 + (d mod 3) * 2, _t * 120 + d * 20, (d mod 4 == 0) ? gold : gold2, live * 0.85 * tw);
    }

    // 星系核
    fx_star_shape(_x, cy, 22, _t * 90, gold, live * 0.95);
    fx_star_shape(_x, cy, 11, _t * 90, gold2, live);

    // 护甲：六边形盾
    var armor = clamp((_t - 0.3) / 0.25, 0, 1);
    if (armor > 0)
    {
        var r = 60 * armor;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 40 + e * 60;
            var a1 = _t * 40 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * armor);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(r, a0), _y - 70 + lengthdir_y(r, a0),
                _x + lengthdir_x(r, a1), _y - 70 + lengthdir_y(r, a1), 2.4);
        }
    }

    // 分给其他友方的护甲片
    if (share > 0 && instance_exists(obj_hand_controller))
    {
        for (var i = 0; i < array_length(obj_hand_controller.party_insts); i++)
        {
            var ally = obj_hand_controller.party_insts[i];
            if (!instance_exists(ally) || ally == obj_hand_controller.char_2 || !char_is_alive(ally)) continue;

            var se = share * share * (3 - 2 * share);
            var px2 = lerp(_x, ally.x, se);
            var py2 = lerp(_y - 70, ally.y - 70, se) - sin(se * pi) * 80;
            fx_star_shape(px2, py2, 12, _t * 200, gold, live * 0.95);
            fx_star_shape(px2, py2, 6, _t * 200, gold2, live);
        }
    }

    gpu_set_blendmode(0);

    fx_glow(_x, cy, 110, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 漫步繁星之畔（常驻）：角色身周是一片疏密有致的星空，而不是一条铺好的路
function fx_chen_star_path(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var gy = min(_y + 150, room_height - 330);
    var breathe = 0.5 + 0.5 * sin(_time * 1.1);
    var live = _a * (0.7 + breathe * 0.2 + _pulse * 0.5);

    gpu_set_blendmode(1);

    // ---- 星云：几团缓慢漂移的柔光，制造纵深 ----
    for (var n = 0; n < 5; n++)
    {
        var nu = frac(n * 0.21 + _time * 0.02);
        var nx = _x - 260 + nu * 520 + sin(_time * 0.3 + n * 1.7) * 24;
        var ny = gy - 40 - frac(n * 0.37) * 150 + cos(_time * 0.25 + n) * 14;
        var nr = 70 + (n mod 3) * 40;

        draw_set_alpha(live * 0.05);
        draw_set_color((n mod 2 == 0) ? blue : deep);
        draw_circle(nx, ny, nr, false);
        draw_set_alpha(live * 0.035);
        draw_circle(nx, ny, nr * 1.7, false);
    }

    // ---- 星点：远处更密更小，近处更疏更大；各自闪烁并缓慢漂移 ----
    for (var s = 0; s < 34; s++)
    {
        var sdepth = frac(s * 0.613);              // 0 近 ~ 1 远
        var sx = _x + (frac(s * 0.371) - 0.5) * lerp(560, 760, sdepth);
        var sy = gy + 30 - sdepth * 230 + (frac(s * 0.137) - 0.5) * 60;
        var drift_x = sin(_time * (0.25 + sdepth * 0.2) + s * 1.3) * (6 + sdepth * 10);
        var drift_y = cos(_time * (0.2 + sdepth * 0.15) + s * 2.1) * (4 + sdepth * 8);
        var tw = 0.45 + 0.55 * abs(sin(_time * (1.2 + sdepth) + s * 1.9));
        var size = lerp(7.5, 3.2, sdepth) * (0.7 + 0.5 * tw);

        fx_star_shape(sx + drift_x, sy + drift_y, size, _time * 20 + s * 20,
            (s mod 4 == 0) ? gold : gold2, live * (0.45 + 0.5 * tw) * lerp(1.0, 0.6, sdepth));
    }

    // ---- 偶有星屑横向飘过（方向各不相同） ----
    for (var d = 0; d < 8; d++)
    {
        var du = frac(_time * 0.18 + d * 0.125);
        var ddir = (d mod 2 == 0) ? 1 : -1;
        var dx = _x + ddir * (-260 + du * 520);
        var dy = gy - 30 - frac(d * 0.43) * 190 + sin(du * 6 + d) * 16;

        draw_set_alpha(live * 0.5 * sin(du * pi));
        draw_set_color(pale);
        draw_line_width(dx, dy, dx - ddir * 16, dy - 3, 1.6);
    }

    // ---- 触发时：整片星空亮一下 ----
    if (_pulse > 0)
    {
        for (var p = 0; p < 10; p++)
        {
            var pa = _time * 0.6 + p * 0.628;
            var pr = 60 + (p mod 3) * 50;
            draw_set_alpha(live * _pulse * 0.5);
            draw_set_color(gold2);
            draw_circle(_x + lengthdir_x(pr, pa), gy - 90 + lengthdir_y(pr * 0.4, pa), 2.4, false);
        }
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 许愿星（常驻）：一颗许愿星绕着尘缓缓飞行，身后拖着星屑
function fx_chen_wishing_star(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var live = _a * (0.8 + _pulse * 0.4);
    var cy = _y - 170;
    var ang = _time * 50;
    var sx = _x + lengthdir_x(80, ang);
    var sy = cy + lengthdir_y(26, ang);

    gpu_set_blendmode(1);

    // 拖尾
    for (var t = 1; t <= 12; t++)
    {
        var ta = ang - t * 7;
        draw_set_alpha(live * 0.6 * (1 - t / 12));
        draw_set_color(gold);
        draw_line_width(sx, sy, _x + lengthdir_x(80, ta), cy + lengthdir_y(26, ta), 5 - t * 0.35);
    }

    // 许愿星本体
    fx_star_shape(sx, sy, 16 + _pulse * 8, _time * 90, gold, live * 0.95);
    fx_star_shape(sx, sy, 8 + _pulse * 4, _time * 90, gold2, live);

    // 星屑
    for (var d = 0; d < 8; d++)
    {
        var du = frac(_time * 0.5 + d * 0.137);
        var da = ang - du * 120;
        fx_star_shape(_x + lengthdir_x(80 + du * 20, da), cy + lengthdir_y(26 + du * 10, da),
            3 + (d mod 2) * 2, _time * 150 + d * 30, gold2, live * 0.7 * (1 - du));
    }

    // 占卜时亮起的光圈
    if (_pulse > 0)
    {
        draw_set_alpha(live * _pulse * 0.4);
        draw_set_color(blue);
        draw_circle(sx, sy, 26 + _pulse * 16, true);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星象：抽到时一组星座在头顶一闪而过，同时凝出护甲星盾
function fx_chen_constellation(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var show = clamp(_t / 0.3, 0, 1);
    var armor = clamp((_t - 0.25) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var cy = _y - 190;

    gpu_set_blendmode(1);

    // 星座图：参宿一闪而过
    var ch = fx_star_project("orion", _x, cy, 100);
    fx_star_draw_chart(ch, _t * 6, live * show, blue, pale, gold, 1.4, 2.4, show);

    // 护甲星盾
    if (armor > 0)
    {
        var r = 46 * armor;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 50 + e * 60;
            var a1 = _t * 50 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * armor);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(r, a0), _y - 60 + lengthdir_y(r, a0),
                _x + lengthdir_x(r, a1), _y - 60 + lengthdir_y(r, a1), 2.2);
        }
        fx_star_shape(_x, _y - 60, 11 * armor, _t * 90, gold, live * 0.9);
    }

    gpu_set_blendmode(0);

    if (armor > 0) fx_glow(_x, _y - 60, 70 * armor, blue, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 明澈（常驻）：脚下一汪澄澈的星水，水面泛起涟漪并映出星影
function fx_chen_clear_water(_x, _y, _time, _pulse, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var gy = min(_y + 150, room_height - 330);
    var breathe = 0.5 + 0.5 * sin(_time * 1.1);
    var live = _a * (0.7 + breathe * 0.2 + _pulse * 0.5);

    gpu_set_blendmode(1);

    // 水面
    draw_set_alpha(live * 0.14);
    draw_set_color(deep);
    draw_ellipse(_x - 150, gy - 40, _x + 150, gy + 44, false);

    // 涟漪：四圈向外扩散
    for (var r = 0; r < 4; r++)
    {
        var rp = frac(_time * 0.25 + r * 0.25);
        var rr = 30 + rp * 120;
        draw_set_alpha(live * 0.55 * (1 - rp));
        draw_set_color((r mod 2 == 0) ? pale : blue);
        draw_ellipse(_x - rr, gy - rr * 0.28, _x + rr, gy + rr * 0.28, true);
    }

    // 水面映出的星影
    for (var s = 0; s < 8; s++)
    {
        var sa = _time * 20 + s * 45;
        var sr = 60 + (s mod 3) * 26;
        var tw = 0.5 + 0.5 * abs(sin(_time * 2.2 + s * 1.7));
        fx_star_shape(_x + lengthdir_x(sr, sa), gy + lengthdir_y(sr * 0.28, sa),
            4 + tw * 4, _time * 40 + s * 20, gold, live * (0.5 + 0.4 * tw));
    }

    // 触发时一圈牌影浮出
    if (_pulse > 0)
    {
        draw_set_alpha(live * _pulse * 0.5);
        draw_set_color(pale);
        draw_line_width(_x - 26, gy - 60, _x + 26, gy - 60, 2);
        draw_line_width(_x + 26, gy - 60, _x + 26, gy - 20, 2);
        draw_line_width(_x + 26, gy - 20, _x - 26, gy - 20, 2);
        draw_line_width(_x - 26, gy - 20, _x - 26, gy - 60, 2);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 换斗：选中的牌沉入牌堆底，随后三张新牌自牌堆浮起
function fx_chen_swap_deck(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var sink = clamp(_t / 0.4, 0, 1);
    var draw3 = clamp((_t - 0.35) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var deck_x = room_width * 0.10;
    var deck_y = room_height * 0.80;
    if (instance_exists(obj_hand_controller))
    {
        deck_x = obj_hand_controller.deck_pile_x;
        deck_y = obj_hand_controller.deck_pile_y;
    }

    // 沉入牌堆底的牌影
    var se = sink * sink;
    var cx = lerp(_x, deck_x, se);
    var cy = lerp(_y - 120, deck_y, se) - sin(se * pi) * 60;

    gpu_set_blendmode(1);
    draw_set_alpha(live * 0.5);
    draw_set_color(deep);
    draw_line_width(cx, cy, deck_x, deck_y, 10);
    gpu_set_blendmode(0);

    fx_card_ghost(cx, cy, 52 * (1 - se * 0.4), 72 * (1 - se * 0.4), -10 + se * 30, blue, live * (1 - se * 0.5));

    // 三张新牌浮起
    if (draw3 > 0)
    {
        for (var c = 0; c < 3; c++)
        {
            var cu = clamp(draw3 - c * 0.12, 0, 1);
            if (cu <= 0) continue;
            var ce = cu * cu * (3 - 2 * cu);
            var nx = lerp(deck_x, _x + (c - 1) * 60, ce);
            var ny = lerp(deck_y, _y - 110, ce) - sin(ce * pi) * 70;
            fx_card_ghost(nx, ny, 52, 72, (c - 1) * 8, gold, live * ce * 0.9);

            gpu_set_blendmode(1);
            fx_star_shape(nx, ny - 44, 7 * ce, _t * 150 + c * 40, gold2, live * ce);
            gpu_set_blendmode(0);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 沐浴群星：星雨自天而降沐浴全身，护甲星盾凝出，一点星光被存进身前的星匣
function fx_chen_star_bath(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var rain = clamp(_t / 0.35, 0, 1);
    var armor = clamp((_t - 0.3) / 0.3, 0, 1);
    var box = clamp((_t - 0.45) / 0.35, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    // 垂直落下的星光细流
    for (var th = 0; th < 12; th++)
    {
        var tx0 = _x + (th - 5.5) * 22;
        var tu = frac(_t * 1.2 + th * 0.083);
        if (tu > rain) continue;
        var ty0 = _y - 340 + tu * 300;
        draw_set_alpha(live * 0.35 * sin(tu * pi));
        draw_set_color((th mod 3 == 0) ? gold : pale);
        draw_line_width(tx0, ty0, tx0, ty0 + 60, 2);
    }

    // 落在身上的星屑
    for (var d = 0; d < 16; d++)
    {
        var du = frac(_t * 1.1 + d * 0.117);
        if (du > rain) continue;
        var dx = _x + sin(d * 2.3 + _t * 2) * 70;
        var dy = _y - 240 + du * 240;
        fx_star_shape(dx, dy, 4 + (d mod 3) * 2, _t * 180 + d * 30, (d mod 3 == 0) ? gold : gold2, live * 0.85 * sin(du * pi));
    }

    // 护甲星盾
    if (armor > 0)
    {
        var r = 56 * armor;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 40 + e * 60;
            var a1 = _t * 40 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * armor);
            draw_set_color(pale);
            draw_line_width(_x + lengthdir_x(r, a0), _y - 60 + lengthdir_y(r, a0),
                _x + lengthdir_x(r, a1), _y - 60 + lengthdir_y(r, a1), 2.2);
        }
    }

    // 存给下回合的星匣
    if (box > 0)
    {
        var bxp = _x + 90;
        var byp = _y - 150;
        var br = 22 * box;
        draw_set_alpha(live * 0.6 * box);
        draw_set_color(blue);
        draw_circle(bxp, byp, br, true);
        fx_star_shape(bxp, byp, 10 * box, _t * 120, gold, live * 0.95);
        fx_star_shape(bxp, byp, 5 * box, _t * 120, gold2, live);
    }

    gpu_set_blendmode(0);

    if (armor > 0) fx_glow(_x, _y - 60, 80 * armor, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星垂人间：一颗星自天际垂落，降到目标头顶后凝成护甲星盾
function fx_chen_star_descend(_tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var fall = clamp(_t / 0.45, 0, 1);
    var fall_e = fall * fall * (3 - 2 * fall);
    var armor = clamp((_t - 0.4) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var sx = _tx;
    var sy = lerp(_ty - 520, _ty - 150, fall_e);

    gpu_set_blendmode(1);

    // 垂落的光线
    draw_set_alpha(live * 0.2);
    draw_set_color(deep);
    draw_line_width(sx, sy - 260, sx, sy, 16);
    draw_set_alpha(live * 0.5);
    draw_set_color(blue);
    draw_line_width(sx, sy - 220, sx, sy, 5);
    draw_set_alpha(live * 0.9);
    draw_set_color(pale);
    draw_line_width(sx, sy - 160, sx, sy, 1.6);

    // 垂落的星
    fx_star_shape(sx, sy, 22, _t * 120, gold, live * 0.95);
    fx_star_shape(sx, sy, 11, _t * 120, gold2, live);

    // 沿途的星屑
    for (var d = 0; d < 10; d++)
    {
        var du = frac(d * 0.137 + _t * 0.8);
        var dx = sx + sin(d * 2.3) * 24;
        var dy = sy - 240 + du * 240;
        fx_star_shape(dx, dy, 4 + (d mod 2) * 2, _t * 160 + d * 30, gold2, live * 0.7 * sin(du * pi));
    }

    // 护甲星盾
    if (armor > 0)
    {
        var r = 54 * armor;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 45 + e * 60;
            var a1 = _t * 45 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * armor);
            draw_set_color(pale);
            draw_line_width(_tx + lengthdir_x(r, a0), _ty - 60 + lengthdir_y(r, a0),
                _tx + lengthdir_x(r, a1), _ty - 60 + lengthdir_y(r, a1), 2.2);
        }
        fx_star_shape(_tx, _ty - 60, 12 * armor, _t * 90, gold, live * 0.9);
    }

    gpu_set_blendmode(0);

    if (armor > 0) fx_glow(_tx, _ty - 60, 76 * armor, deep, live * 0.3);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 摘星入梦：一只光之手自掌心探向夜空，摘下星屑落入梦中
function fx_chen_pluck_star(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var reach = clamp(_t / 0.35, 0, 1);
    var reach_e = reach * reach * (3 - 2 * reach);
    var pluck = clamp((_t - 0.35) / 0.4, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var ax = _x + 20;
    var ay = _y - 110;
    var hx = _x + 60;
    var hy = lerp(ay, _y - 330, reach_e);

    gpu_set_blendmode(1);

    // 光之臂
    var prev_x = ax;
    var prev_y = ay;
    for (var s = 1; s <= 14; s++)
    {
        var u = (s / 14) * reach_e;
        var px = lerp(ax, hx, u) + sin(u * pi) * 20;
        var py = lerp(ay, hy, u);
        draw_set_alpha(live * 0.3);
        draw_set_color(blue);
        draw_line_width(prev_x, prev_y, px, py, 14 - u * 6);
        draw_set_alpha(live * 0.8);
        draw_set_color(pale);
        draw_line_width(prev_x, prev_y, px, py, 3 - u);
        prev_x = px;
        prev_y = py;
    }

    // 掌心的星
    fx_star_shape(prev_x, prev_y, 14, _t * 150, gold, live * 0.95);
    fx_star_shape(prev_x, prev_y, 7, _t * 150, gold2, live);

    // 摘下的星屑落回身上
    for (var d = 0; d < 10; d++)
    {
        var du = clamp((pluck - d * 0.06) / 0.6, 0, 1);
        if (du <= 0) continue;
        var dx = lerp(hx, _x + (d - 4.5) * 12, du);
        var dy = lerp(hy, _y - 70, du * du);
        fx_star_shape(dx, dy, 5 + (d mod 3) * 2, _t * 200 + d * 30, (d mod 2 == 0) ? gold : gold2, live * 0.85 * (1 - du * 0.4));
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 摘星入梦：占卜结算时，一点星光飞向受益的角色
function fx_chen_star_gift(_x, _y, _t, _a)
{
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);
    var blue = make_color_rgb(110, 196, 255);

    var fly = clamp(_t / 0.6, 0, 1);
    var fly_e = fly * fly * (3 - 2 * fly);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var sx = _x + 180;
    var sy = _y - 320;
    var mx = lerp(sx, _x, fly_e);
    var my = lerp(sy, _y - 70, fly_e) - sin(fly_e * pi) * 60;

    gpu_set_blendmode(1);

    var prev_x = mx;
    var prev_y = my;
    for (var t = 1; t <= 8; t++)
    {
        var tu = clamp(fly_e - t * 0.05, 0, 1);
        var tx = lerp(sx, _x, tu);
        var ty = lerp(sy, _y - 70, tu) - sin(tu * pi) * 60;
        draw_set_alpha(live * 0.6 * (1 - t / 8));
        draw_set_color(gold);
        draw_line_width(prev_x, prev_y, tx, ty, 4 - t * 0.4);
        prev_x = tx;
        prev_y = ty;
    }

    fx_star_shape(mx, my, 14, _t * 200, gold, live * 0.95);
    fx_star_shape(mx, my, 7, _t * 200, gold2, live);

    draw_set_alpha(live * 0.4 * fly_e);
    draw_set_color(blue);
    draw_circle(_x, _y - 70, 26 * fly_e + 6, true);

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 星笺：一封带星印的信笺飞向目标，展开后凝成魔法护甲
function fx_chen_star_letter(_sx, _sy, _tx, _ty, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var pale = make_color_rgb(238, 250, 255);
    var gold = make_color_rgb(255, 214, 130);

    var fly = clamp(_t / 0.4, 0, 1);
    var fly_e = fly * fly * (3 - 2 * fly);
    var open = clamp((_t - 0.4) / 0.3, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    var lx = lerp(_sx + 30, _tx, fly_e);
    var ly = lerp(_sy - 110, _ty - 80, fly_e) - sin(fly_e * pi) * 90;

    gpu_set_blendmode(1);

    // 飞行拖尾
    if (fly < 1)
    {
        var prev_x = lx;
        var prev_y = ly;
        for (var t = 1; t <= 8; t++)
        {
            var tu = clamp(fly_e - t * 0.05, 0, 1);
            var tx = lerp(_sx + 30, _tx, tu);
            var ty = lerp(_sy - 110, _ty - 80, tu) - sin(tu * pi) * 90;
            draw_set_alpha(live * 0.5 * (1 - t / 8));
            draw_set_color(blue);
            draw_line_width(prev_x, prev_y, tx, ty, 5 - t * 0.4);
            prev_x = tx;
            prev_y = ty;
        }
    }

    // 信笺：菱形折页 + 星印
    var w = 30 + open * 22;
    var h = 22 + open * 10;
    draw_set_alpha(live * 0.2);
    draw_set_color(blue);
    draw_triangle(lx - w, ly, lx, ly - h, lx + w, ly, false);
    draw_triangle(lx - w, ly, lx + w, ly, lx, ly + h, false);
    draw_set_alpha(live * 0.85);
    draw_set_color(pale);
    draw_line_width(lx - w, ly, lx, ly - h, 2);
    draw_line_width(lx, ly - h, lx + w, ly, 2);
    draw_line_width(lx + w, ly, lx, ly + h, 2);
    draw_line_width(lx, ly + h, lx - w, ly, 2);
    fx_star_shape(lx, ly, 10, _t * 150, gold, live * 0.95);

    // 展开后的魔法护甲
    if (open > 0)
    {
        var r = 50 * open;
        for (var e = 0; e < 6; e++)
        {
            var a0 = _t * 45 + e * 60;
            var a1 = _t * 45 + (e + 1) * 60;
            draw_set_alpha(live * 0.8 * open);
            draw_set_color(blue);
            draw_line_width(_tx + lengthdir_x(r, a0), _ty - 60 + lengthdir_y(r, a0),
                _tx + lengthdir_x(r, a1), _ty - 60 + lengthdir_y(r, a1), 2.2);
        }
        draw_set_alpha(live * 0.35 * open);
        draw_set_color(deep);
        draw_circle(_tx, _ty - 60, r * 0.7, false);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 许下你的明天：地平线升起一道由星构成的"明天"，手牌被繁星逐张点亮
function fx_chen_tomorrow(_x, _y, _t, _a)
{
    var blue = make_color_rgb(110, 196, 255);
    var deep = make_color_rgb(58, 110, 200);
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var rise = clamp(_t / 0.4, 0, 1);
    var rise_e = rise * rise * (3 - 2 * rise);
    var mark = clamp((_t - 0.25) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;
    var gy = min(_y + 150, room_height - 330);

    gpu_set_blendmode(1);

    // 地平线上升的弧光
    for (var r = 0; r < 3; r++)
    {
        var rr = (160 + r * 60) * rise_e;
        draw_set_alpha(live * (0.5 - r * 0.13));
        draw_set_color((r == 0) ? gold : blue);
        draw_ellipse(_x - rr, gy - rr * 0.30, _x + rr, gy + rr * 0.30, true);
    }

    // 弧光上的星
    for (var s = 0; s < 10; s++)
    {
        var sa = -170 + s * 16;
        var sr = 160 * rise_e;
        fx_star_shape(_x + lengthdir_x(sr, sa), gy + lengthdir_y(sr * 0.30, sa),
            5 + (s mod 3) * 2, _t * 120 + s * 30, (s mod 2 == 0) ? gold : gold2, live * 0.9);
    }

    // 手牌被繁星点亮
    for (var c = 0; c < 6; c++)
    {
        var lit = clamp(mark * 6 - c, 0, 1);
        if (lit <= 0) continue;
        var cx = _x + (c - 2.5) * 48;
        var cy = _y - 150 + sin(c * 1.3) * 10;
        fx_star_shape(cx, cy, 11 * lit, _t * 150 + c * 40, gold, live * 0.95);
        fx_star_shape(cx, cy, 5.5 * lit, _t * 150 + c * 40, gold2, live);
    }

    gpu_set_blendmode(0);

    fx_glow(_x, gy, 150 * rise_e, deep, live * 0.25);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 为一万个心愿摘下星星：无数愿望星点升向夜空，其中一颗被摘下带回
function fx_chen_million_wishes(_x, _y, _t, _a)
{
    var gold = make_color_rgb(255, 214, 130);
    var gold2 = make_color_rgb(255, 246, 200);

    var rise = clamp(_t / 0.45, 0, 1);
    var pluck = clamp((_t - 0.35) / 0.45, 0, 1);
    var fade = clamp((1 - _t) / 0.2, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    // 升起的愿望星点
    for (var w = 0; w < 28; w++)
    {
        var wu = frac(_t * 0.9 + w * 0.037);
        if (wu > rise) continue;
        var wx = _x + (frac(w * 0.371) - 0.5) * 460 + sin(wu * 5 + w) * 12;
        var wy = _y + 40 - wu * 420;
        var tw = 0.5 + 0.5 * abs(sin(_t * 6 + w * 1.9));
        fx_star_shape(wx, wy, 3 + (w mod 3) * 2, _t * 140 + w * 20,
            (w mod 4 == 0) ? gold : gold2, live * 0.8 * tw * sin(wu * pi));
    }

    // 被摘下的那一颗
    if (pluck > 0)
    {
        var pe = pluck * pluck * (3 - 2 * pluck);
        var px = lerp(_x + 120, _x + 30, pe);
        var py = lerp(_y - 330, _y - 110, pe) - sin(pe * pi) * 40;

        var prev_x = px;
        var prev_y = py;
        for (var t = 1; t <= 9; t++)
        {
            var tu = clamp(pe - t * 0.05, 0, 1);
            var tx = lerp(_x + 120, _x + 30, tu);
            var ty = lerp(_y - 330, _y - 110, tu) - sin(tu * pi) * 40;
            draw_set_alpha(live * 0.6 * (1 - t / 9));
            draw_set_color(gold);
            draw_line_width(prev_x, prev_y, tx, ty, 5 - t * 0.4);
            prev_x = tx;
            prev_y = ty;
        }

        fx_star_shape(px, py, 20, _t * 180, gold, live * 0.95);
        fx_star_shape(px, py, 10, _t * 180, gold2, live);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 空间层次工具：深度缩放、地面投影、带侧面的实体碎片
// ============================================================

// 按深度（-1 远 ~ 1 近）返回缩放系数
function fx_depth_k(_dz)
{
    return 0.72 + 0.28 * (_dz * 0.5 + 0.5);
}

// 按深度返回亮度系数：远处更暗
function fx_depth_a(_dz)
{
    return 0.55 + 0.45 * (_dz * 0.5 + 0.5);
}

// 地面投影：飞行物越高，影子越大越淡（调用前不要开加法混合）
function fx_ground_shadow(_x, _gy, _w, _h, _a, _height)
{
    var k = clamp(1 - _height / 640, 0.2, 1);
    var spread = 1.5 - 0.5 * k;

    draw_set_alpha(_a * 0.45 * k);
    draw_set_color(make_color_rgb(6, 10, 24));
    draw_ellipse(_x - _w * spread, _gy - _h * spread, _x + _w * spread, _gy + _h * spread, false);
}

// 带侧面的实体碎片：正面 + 侧切面 + 棱线高光（亮度区分前后）
function fx_shard3d(_x, _y, _len, _wid, _dir, _col_face, _col_side, _col_edge, _a)
{
    var px = lengthdir_x(1, _dir + 90);
    var py = lengthdir_y(1, _dir + 90);
    var tx = _x + lengthdir_x(_len, _dir);
    var ty = _y + lengthdir_y(_len, _dir);
    var bx = _x - lengthdir_x(_len * 0.35, _dir);
    var by = _y - lengthdir_y(_len * 0.35, _dir);
    var mx = _x + lengthdir_x(_len * 0.25, _dir);
    var my = _y + lengthdir_y(_len * 0.25, _dir);
    var off = _wid * 0.45;

    // 侧面：向一侧偏移的切面
    draw_set_alpha(_a * 0.5);
    draw_set_color(_col_side);
    draw_triangle(mx, my, mx + px * off, my + py * off, tx, ty, false);
    draw_triangle(bx, by, mx, my, mx + px * off, my + py * off, false);

    // 正面
    draw_set_alpha(_a * 0.85);
    draw_set_color(_col_face);
    draw_triangle(bx, by, mx - px * _wid, my - py * _wid, tx, ty, false);
    draw_triangle(mx - px * _wid, my - py * _wid, tx, ty, mx + px * _wid * 0.3, my + py * _wid * 0.3, false);

    // 棱线高光
    draw_set_alpha(_a);
    draw_set_color(_col_edge);
    draw_line_width(bx, by, tx, ty, 1.8);
    draw_line_width(mx - px * _wid, my - py * _wid, tx, ty, 1.2);
}

// 演出节奏工具：起势阶段的环境压暗（让高潮更亮）
// 用多圈渐隐 + 轻微全屏压暗，避免出现一块实心暗圆
function fx_stage_dim(_cx, _cy, _radius, _a)
{
    draw_set_color(make_color_rgb(4, 8, 22));

    for (var i = 0; i < 7; i++)
    {
        var k = i / 6;
        draw_set_alpha(_a * 0.11 * (1 - k * 0.75));
        draw_circle(_cx, _cy, _radius * (0.45 + 1.55 * k), false);
    }

    // 轻微的全屏压暗，让反差落在整个画面上而不是一个圆盘
    draw_set_alpha(_a * 0.16);
    draw_rectangle(0, 0, room_width, room_height, false);
}

// 余韵：缓慢上升的余烬
function fx_afterglow_embers(_x, _gy, _t, _count, _spread, _col, _a)
{
    for (var e = 0; e < _count; e++)
    {
        var eu = frac(_t * 0.7 + e * 0.091);
        var ex = _x + (frac(e * 0.371) - 0.5) * _spread + sin(eu * 5 + e) * 10;
        var ey = _gy - eu * 170;
        var dz = 0.4 + 0.6 * frac(e * 0.613);
        draw_set_alpha(_a * (1 - eu) * fx_depth_a(dz));
        draw_set_color(_col);
        draw_circle(ex, ey, (1.6 + (e mod 3)) * fx_depth_k(dz), false);
    }
}

// ============================================================
// 传说卡（金卡）加重演出 + 连携点缀
// ============================================================

// 尘的传说卡演出种类
function chen_legend_kind(_kind)
{
    switch (_kind)
    {
        case "chen_pretty": case "chen_milky_way": case "chen_assist_star":
        case "chen_night_river": case "chen_wish_star": case "chen_supernova":
        case "chen_dawn": case "chen_first_page": case "chen_voyage":
        case "chen_cheer": case "chen_galaxy": case "chen_tomorrow":
        case "chen_million_wishes":
            return true;
    }
    return false;
}

// 传说卡的额外金色星辉：双层刻度金环 + 环绕金羽（带深度）+ 顶部星冠 + 地面金色涟漪
function fx_legend_flourish(_x, _y, _time, _a)
{
    var gold = make_color_rgb(255, 206, 110);
    var gold2 = make_color_rgb(255, 240, 190);
    var gy = min(_y + 150, room_height - 330);

    gpu_set_blendmode(1);

    // 双层反向旋转的刻度金环
    for (var r = 0; r < 2; r++)
    {
        var rr = 96 + r * 34;
        var dir = (r == 0) ? 1 : -1;
        for (var k = 0; k < 16; k++)
        {
            var a0 = _time * 40 * dir + k * 22.5;
            var a1 = a0 + 14;
            draw_set_alpha(_a * (0.5 - r * 0.15));
            draw_set_color((k mod 2 == 0) ? gold : gold2);
            draw_line_width(_x + lengthdir_x(rr, a0), _y - 70 + lengthdir_y(rr * 0.42, a0),
                _x + lengthdir_x(rr, a1), _y - 70 + lengthdir_y(rr * 0.42, a1), 2.2);
        }
    }

    // 环绕的金羽：六道带拖尾的光羽，近处更粗更亮
    for (var f = 0; f < 6; f++)
    {
        var fa = _time * 70 + f * 60;
        var fr = 120;
        var dz = sin(degtorad(fa));
        var fxp = _x + lengthdir_x(fr, fa);
        var fyp = _y - 70 + lengthdir_y(fr * 0.42, fa);

        draw_set_alpha(_a * 0.7 * fx_depth_a(dz));
        draw_set_color(gold2);
        draw_line_width(fxp, fyp, _x + lengthdir_x(fr, fa - 26), _y - 70 + lengthdir_y(fr * 0.42, fa - 26),
            3 * fx_depth_k(dz));
        fx_star_shape(fxp, fyp, 6 * fx_depth_k(dz), _time * 120 + f * 30, gold, _a * fx_depth_a(dz));
    }

    // 顶部星冠
    for (var c = 0; c < 5; c++)
    {
        var ca = -90 + (c - 2) * 24;
        draw_set_alpha(_a * 0.8);
        draw_set_color(gold);
        draw_line_width(_x + lengthdir_x(26, ca), _y - 170 + lengthdir_y(26, ca),
            _x + lengthdir_x(58, ca), _y - 170 + lengthdir_y(58, ca), 2.4);
        fx_star_shape(_x + lengthdir_x(58, ca), _y - 170 + lengthdir_y(58, ca), 6, _time * 90 + c * 40, gold2, _a);
    }

    // 地面金色涟漪
    for (var g = 0; g < 3; g++)
    {
        var gp = frac(_time * 0.5 + g * 0.33);
        var gr = 60 + gp * 150;
        draw_set_alpha(_a * 0.4 * (1 - gp));
        draw_set_color(gold);
        draw_ellipse(_x - gr, gy - gr * 0.26, _x + gr, gy + gr * 0.26, true);
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 演出同步与分类工具（主体动画与粒子共用同一份时间）
// ============================================================

// 主体动画的高潮时刻（0~1）：演出函数与粒子触发共用这一份数值，
// 以后调整动画速度时粒子不会再错位。返回 -1 表示这张牌没有"命中"粒子。
function chen_hit_time(_kind)
{
    switch (_kind)
    {
        case "chen_comet":          return 0.60;   // 彗星落地
        case "chen_falling_star":   return 0.48;   // 大流星砸地
        case "chen_star_beam":      return 0.55;   // 星枪贯穿完成
        case "chen_star_needle":    return 0.40;   // 星针钉入
        case "chen_supernova":      return 0.30;   // 坍缩结束、开始爆发
        case "chen_white_tiger":    return 0.70;   // 三道爪痕撕完
        case "chen_dipper_strike":  return 0.50;   // 光枪命中
        case "chen_bow":            return 0.60;   // 光矢命中
        case "chen_judge_eye":      return 0.70;   // 裁决光束落地
        case "chen_star_extinguish": return 0.65;  // 星被掐灭
        case "chen_polar_star":     return 0.28;   // 光柱落下
        case "chen_guest_star":     return 0.85;   // 新星光丝落地
        case "chen_star_seal":      return 0.65;   // 印记压下
        case "chen_moon_pull":      return 0.60;   // 月牙斩命中
        case "chen_star_dots":      return 0.75;   // 光束命中
    }
    return -1;
}

// 余韵配色：按卡牌主题区分，不再统一金色
function chen_theme_color(_kind)
{
    switch (_kind)
    {
        // 紫：封印、掐灭、咒文
        case "chen_star_seal": case "chen_star_extinguish": case "chen_witch_rune":
            return make_color_rgb(170, 150, 255);

        // 粉：欢呼、祈愿、愿望
        case "chen_cheer": case "chen_wish_star": case "chen_million_wishes":
            return make_color_rgb(255, 170, 210);

        // 暖金：晨光、寿星、明日、书页
        case "chen_dawn": case "chen_longevity_star": case "chen_tomorrow": case "chen_first_page":
            return make_color_rgb(255, 214, 130);

        // 青：星水、天河、栈道
        case "chen_clear_water": case "chen_milky_way": case "chen_star_path":
            return make_color_rgb(140, 230, 255);

        default:
            return make_color_rgb(190, 220, 255);
    }
}

// 传说卡的额外演出：按卡牌自己的视觉语言给不同的点缀，不共用同一套装饰
function fx_legend_accent(_kind, _x, _y, _time, _a)
{
    var gold = make_color_rgb(255, 206, 110);
    var gold2 = make_color_rgb(255, 240, 190);
    var blue = make_color_rgb(120, 196, 255);
    var gy = min(_y + 150, room_height - 330);

    gpu_set_blendmode(1);

    switch (_kind)
    {
        case "chen_milky_way": case "chen_galaxy": case "chen_night_river":
            // 星河类：一条横跨头顶的星云带
            for (var b = 0; b < 2; b++)
            {
                var prev_x = _x - 260;
                var prev_y = _y - 250 + b * 40;
                for (var s = 1; s <= 22; s++)
                {
                    var u = s / 22;
                    var px = _x - 260 + u * 520;
                    var py = _y - 250 + b * 40 - sin(u * pi) * 70 + sin(u * 7 + _time) * 8;
                    draw_set_alpha(_a * 0.16);
                    draw_set_color(blue);
                    draw_line_width(prev_x, prev_y, px, py, 34);
                    draw_set_alpha(_a * 0.4);
                    draw_set_color(gold2);
                    draw_line_width(prev_x, prev_y, px, py, 2);
                    prev_x = px;
                    prev_y = py;
                }
            }
            for (var st = 0; st < 18; st++)
            {
                var su = (st + 0.5) / 18;
                var tw = 0.5 + 0.5 * abs(sin(_time * 2 + st * 1.7));
                fx_star_shape(_x - 260 + su * 520, _y - 250 - sin(su * pi) * 70 + (st mod 3) * 16,
                    4 + tw * 5, _time * 30 + st * 20, (st mod 3 == 0) ? gold : gold2, _a * (0.6 + 0.4 * tw));
            }
            break;

        case "chen_supernova":
            // 爆发类：坍缩前的收缩光环 + 爆发后的长余辉
            for (var r = 0; r < 3; r++)
            {
                var rp = frac(_time * 0.6 + r * 0.33);
                draw_set_alpha(_a * 0.5 * (1 - rp));
                draw_set_color((r == 1) ? gold2 : blue);
                draw_circle(_x, _y - 40, 60 + rp * 220, true);
            }
            for (var ray = 0; ray < 12; ray++)
            {
                var ra = ray * 30 + _time * 20;
                draw_set_alpha(_a * 0.4);
                draw_set_color(gold);
                draw_line_width(_x + lengthdir_x(70, ra), _y - 40 + lengthdir_y(70, ra),
                    _x + lengthdir_x(230, ra), _y - 40 + lengthdir_y(230, ra), 2.4);
            }
            break;

        case "chen_tomorrow": case "chen_dawn":
            // 明日类：地平线上升起的晨辉
            for (var h = 0; h < 14; h++)
            {
                var hu = h / 13;
                var hx = _x - 300 + hu * 600;
                draw_set_alpha(_a * 0.3);
                draw_set_color((h mod 2 == 0) ? gold : gold2);
                draw_line_width(hx, gy, hx + sin(_time + h) * 14, gy - 120 - (h mod 3) * 50, 2.4);
            }
            draw_set_alpha(_a * 0.35);
            draw_set_color(gold);
            draw_ellipse(_x - 300, gy - 30, _x + 300, gy + 30, true);
            break;

        case "chen_cheer": case "chen_assist_star":
            // 欢庆类：彩色星屑雨
            for (var c = 0; c < 22; c++)
            {
                var cu = frac(_time * 0.7 + c * 0.083);
                var cxp = _x + (frac(c * 0.371) - 0.5) * 520 + sin(cu * 6 + c) * 12;
                var cyp = _y - 330 + cu * 360;
                var ccol = (c mod 3 == 0) ? make_color_rgb(255, 150, 200)
                    : ((c mod 3 == 1) ? gold : blue);
                fx_star_shape(cxp, cyp, 4 + (c mod 3) * 2, _time * 150 + c * 20, ccol, _a * sin(cu * pi));
            }
            break;

        case "chen_wish_star": case "chen_million_wishes": case "chen_pretty": case "chen_first_page":
            // 许愿类：三道不同角度的许愿流星
            for (var m = 0; m < 3; m++)
            {
                var mu = frac(_time * 0.5 + m * 0.33);
                var mdir = 20 + m * 28;
                var mx = _x - 300 + mu * 600;
                var my = _y - 320 + mu * 160 - sin(mu * pi) * 40;
                var prev_x2 = mx;
                var prev_y2 = my;
                for (var t = 1; t <= 9; t++)
                {
                    var tu = clamp(mu - t * 0.03, 0, 1);
                    var tx = _x - 300 + tu * 600;
                    var ty = _y - 320 + tu * 160 - sin(tu * pi) * 40;
                    draw_set_alpha(_a * 0.6 * (1 - t / 9));
                    draw_set_color(gold2);
                    draw_line_width(prev_x2, prev_y2, tx, ty, 5 - t * 0.45);
                    prev_x2 = tx;
                    prev_y2 = ty;
                }
                fx_star_shape(mx, my, 9, _time * 200 + m * 60, gold, _a * 0.9);
            }
            break;

        case "chen_voyage":
            // 远航类：星舟拖出的长尾迹
            var prev_x3 = _x + 260;
            var prev_y3 = _y - 220;
            for (var v = 1; v <= 24; v++)
            {
                var vu = v / 24;
                var vx = _x + 260 - vu * 520;
                var vy = _y - 220 + sin(vu * 6 + _time * 2) * 22;
                draw_set_alpha(_a * 0.4 * (1 - vu * 0.5));
                draw_set_color((v mod 2 == 0) ? gold : blue);
                draw_line_width(prev_x3, prev_y3, vx, vy, 4);
                prev_x3 = vx;
                prev_y3 = vy;
            }
            fx_star_shape(prev_x3, prev_y3, 12, _time * 180, gold2, _a);
            break;

        default:
            // 没有专属点缀的传说卡：只给几颗按主题色缓慢漂移的星，不套金色光环
            for (var k = 0; k < 8; k++)
            {
                var ks = frac(k * 0.137 + _time * 0.12);
                var ka = k * 45 + _time * 25;
                var kr = 90 + (k mod 3) * 30;
                var kdz = sin(degtorad(ka));
                fx_star_shape(_x + lengthdir_x(kr, ka), _y - 70 + lengthdir_y(kr * 0.42, ka),
                    (4 + (k mod 3) * 2) * fx_depth_k(kdz), _time * 60 + k * 30,
                    chen_theme_color(_kind), _a * fx_depth_a(kdz) * (0.5 + 0.5 * ks));
            }
            break;
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 传说状态卡的常驻点缀：轻量金环 + 三颗星
function fx_legend_halo(_x, _y, _time, _a)
{
    var gold = make_color_rgb(255, 206, 110);
    var gold2 = make_color_rgb(255, 240, 190);

    gpu_set_blendmode(1);

    for (var k = 0; k < 14; k++)
    {
        var a0 = _time * 24 + k * (360 / 14);
        var a1 = a0 + 16;
        draw_set_alpha(_a * 0.4);
        draw_set_color(gold);
        draw_line_width(_x + lengthdir_x(120, a0), _y - 70 + lengthdir_y(50, a0),
            _x + lengthdir_x(120, a1), _y - 70 + lengthdir_y(50, a1), 2);
    }

    for (var s = 0; s < 3; s++)
    {
        var sa = _time * 40 + s * 120;
        var dz = sin(degtorad(sa));
        fx_star_shape(_x + lengthdir_x(120, sa), _y - 70 + lengthdir_y(50, sa),
            6 * fx_depth_k(dz), _time * 90 + s * 40, gold2, _a * fx_depth_a(dz));
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 连携点缀的颜色：按连携角色逐个区分
function link_accent_color(_owner)
{
    if (!instance_exists(obj_hand_controller)) return make_color_rgb(190, 220, 255);
    if (_owner == obj_hand_controller.char_1) return make_color_rgb(255, 140, 70);   // 苏灵兮：元素火
    if (_owner == obj_hand_controller.char_2) return make_color_rgb(255, 214, 130);  // 尘：星
    if (_owner == obj_hand_controller.char_3) return make_color_rgb(120, 220, 200);  // 三号位：青风
    return make_color_rgb(170, 140, 255);                                             // 四号位：紫
}

// 连携点缀：每张卡的形态都不同，颜色取连携角色的元素
function fx_link_accent(_card_id, _x, _y, _t, _a, _col)
{
    var gy = min(_y + 150, room_height - 330);
    var form = clamp(_t / 0.35, 0, 1);
    var fade = clamp((1 - _t) / 0.25, 0, 1);
    var live = _a * fade;

    gpu_set_blendmode(1);

    switch (_card_id)
    {
        case 158:
            // 星垂人间：元素自地面螺旋升起，缠上目标
            for (var s = 0; s < 3; s++)
            {
                var prev_x = _x + (s - 1) * 40;
                var prev_y = gy;
                for (var k = 1; k <= 14; k++)
                {
                    var u = (k / 14) * form;
                    var ang = s * 120 + u * 320 + _t * 60;
                    var rr = 70 * (1 - u * 0.6);
                    var px = _x + lengthdir_x(rr, ang);
                    var py = gy - u * 210;
                    draw_set_alpha(live * 0.5 * (1 - u * 0.4));
                    draw_set_color(_col);
                    draw_line_width(prev_x, prev_y, px, py, 5 - u * 3);
                    prev_x = px;
                    prev_y = py;
                }
                fx_star_shape(prev_x, prev_y, 9, _t * 200, _col, live);
            }
            break;

        case 159:
            // 摘星入梦：元素星屑绕目标旋成一圈梦环（带远近）
            for (var d = 0; d < 14; d++)
            {
                var da = d * 25.7 + _t * 120;
                var dr = 110 * form;
                var dz = sin(degtorad(da));
                fx_star_shape(_x + lengthdir_x(dr, da), _y - 70 + lengthdir_y(dr * 0.4, da),
                    (4 + (d mod 3) * 2) * fx_depth_k(dz), _t * 160 + d * 30,
                    _col, live * fx_depth_a(dz));
            }
            break;

        case 160:
            // 星笺：元素印章盖在目标身上，化为护甲纹
            var sx = _x;
            var sy = _y - 90;
            for (var e = 0; e < 6; e++)
            {
                var a0 = _t * 40 + e * 60;
                var a1 = _t * 40 + (e + 1) * 60;
                draw_set_alpha(live * 0.8 * form);
                draw_set_color(_col);
                draw_line_width(sx + lengthdir_x(46 * form, a0), sy + lengthdir_y(46 * form, a0),
                    sx + lengthdir_x(46 * form, a1), sy + lengthdir_y(46 * form, a1), 2.4);
            }
            draw_set_alpha(live * 0.35 * form);
            draw_set_color(_col);
            draw_circle(sx, sy, 30 * form, true);
            fx_star_shape(sx, sy, 14 * form, _t * 120, _col, live * 0.95);
            break;

        default:
            // 许下你的明天：元素光带从连携角色流向尘
            for (var b = 0; b < 10; b++)
            {
                var bu = (b / 10) * form;
                draw_set_alpha(live * 0.6 * (1 - bu * 0.5));
                draw_set_color(_col);
                draw_circle(lerp(_x, _x - 260, bu), _y - 70 - sin(bu * pi) * 80,
                    3 + (b mod 2) * 2, false);
            }
            fx_star_shape(_x - 260 * form, _y - 70 - sin(form * pi) * 80, 10, _t * 200, _col, live);
            break;
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 状态动态层：给每种状态持续的运动，避免状态看起来像静态贴图
//   1 防御：表面流光 + 间歇光泽   2 强化：能量聚集 + 周期性亮起
//   3 星辰：星点缓慢移动、远近闪烁   4 寒冷：冰晶生长 + 霜雾扩散
//   5 火焰：火苗跳动             6 风：不规则气流 + 轻盈粒子
// ============================================================
function fx_state_ambient(_card_id, _x, _y, _time, _pulse, _a, _col)
{
    var kind = 2;

    switch (_card_id)
    {
        case 23: kind = 5; break;                                   // 星火与燎原
        case 44: kind = 6; break;                                   // 风息庭
        case 57: case 123: case 149: kind = 1; break;               // 友谊、星幕、此夜无人独行
        case 7: case 120: case 144: case 147: case 152: case 153: case 155: kind = 3; break;
        default: kind = 2; break;
    }

    var live = _a * (0.75 + _pulse * 0.4);
    var cy = _y - 20;   // 锚在地面附近，不再盖住角色躯干

    gpu_set_blendmode(1);

    switch (kind)
    {
        case 1:
            // 防御：表面流光 + 间歇光泽
            for (var g = 0; g < 2; g++)
            {
                var gu = frac(_time * 0.25 + g * 0.5);
                var ga = -60 + gu * 120;
                draw_set_alpha(live * 0.35 * sin(gu * pi));
                draw_set_color(_col);
                draw_line_width(_x + lengthdir_x(46, ga), cy + lengthdir_y(60, ga),
                    _x + lengthdir_x(46, ga + 14), cy + lengthdir_y(60, ga + 14), 3);
            }
            draw_set_alpha(live * 0.12 * (0.5 + 0.5 * sin(_time * 1.6)));
            draw_set_color(_col);
            draw_ellipse(_x - 50, cy - 62, _x + 50, cy + 62, true);
            break;

        case 2:
            // 强化：能量逐渐聚集 + 周期性亮起
            for (var m = 0; m < 8; m++)
            {
                var mu = frac(_time * 0.3 + m * 0.125);
                var ma = m * 45 + _time * 30;
                var mr = 90 * (1 - mu);
                draw_set_alpha(live * 0.5 * sin(mu * pi));
                draw_set_color(_col);
                draw_circle(_x + lengthdir_x(mr, ma), cy + lengthdir_y(mr * 0.6, ma),
                    2 + (m mod 2), false);
            }
            draw_set_alpha(live * 0.16 * power(abs(sin(_time * 0.9)), 3));
            draw_set_color(_col);
            draw_circle(_x, cy, 54, true);
            break;

        case 3:
            // 星辰：星点缓慢移动、远近闪烁
            for (var s = 0; s < 10; s++)
            {
                var sdz = sin(degtorad(s * 36 + _time * 20));
                var sa = s * 36 + _time * 14;
                var sr = 70 + (s mod 3) * 26;
                var tw = 0.4 + 0.6 * abs(sin(_time * (1.0 + (s mod 4) * 0.4) + s * 1.9));
                fx_star_shape(_x + lengthdir_x(sr, sa), cy + lengthdir_y(sr * 0.5, sa),
                    (3.5 + (s mod 3) * 2) * fx_depth_k(sdz), _time * 25 + s * 20,
                    _col, live * tw * fx_depth_a(sdz) * 0.9);
            }
            break;

        case 4:
            // 寒冷：冰晶生长 + 霜雾扩散
            for (var c = 0; c < 6; c++)
            {
                var cu = frac(_time * 0.22 + c * 0.167);
                var ca = c * 60 + 20;
                var cr = 44 + (c mod 2) * 18;
                var icx = _x + lengthdir_x(cr, ca);
                var icy = cy + lengthdir_y(cr * 0.7, ca);
                draw_set_alpha(live * 0.55 * sin(cu * pi));
                draw_set_color(make_color_rgb(210, 240, 255));
                draw_line_width(icx - 6 * cu, icy, icx + 6 * cu, icy, 1.6);
                draw_line_width(icx, icy - 8 * cu, icx, icy + 8 * cu, 1.6);
            }
            draw_set_alpha(live * 0.1);
            draw_set_color(make_color_rgb(200, 230, 255));
            draw_circle(_x + sin(_time * 0.4) * 14, cy, 60, false);
            break;

        case 5:
            // 火焰：火苗跳动
            for (var f = 0; f < 6; f++)
            {
                var fu = frac(_time * 1.4 + f * 0.167);
                var fx0 = _x + (f - 2.5) * 16;
                var fh = 16 + 12 * abs(sin(_time * 3.1 + f * 1.7));
                draw_set_alpha(live * 0.5 * (1 - fu));
                draw_set_color(_col);
                draw_line_width(fx0, cy + 40, fx0 + sin(_time * 4 + f) * 3, cy + 40 - fh * fu, 3);
            }
            break;

        default:
            // 风：不规则气流 + 轻盈粒子
            for (var w = 0; w < 5; w++)
            {
                var wu = frac(_time * 0.5 + w * 0.2);
                var wy = cy - 50 + w * 24;
                var wx = _x - 60 + wu * 120;
                draw_set_alpha(live * 0.4 * sin(wu * pi));
                draw_set_color(_col);
                draw_line_width(wx, wy, wx + 22 + sin(wu * 6) * 8, wy - 4, 1.6);
            }
            break;
    }

    gpu_set_blendmode(0);

    draw_set_alpha(1);
    draw_set_color(c_white);
}

// ============================================================
// 角色遮挡分层：-1 只画身后的部分，1 只画身前的部分，0 全部
// 由 Draw_64 的"身后 → 重画角色 → 身前"三段式驱动
// ============================================================
global.fx_layer = 0;

function fx_layer_ok(_dz)
{
    if (global.fx_layer == 0) return true;
    return (global.fx_layer < 0) ? (_dz < 0) : (_dz >= 0);
}

// 苏灵兮初始牌。以出牌时保存的相位变化细节，不消耗战斗随机数。
function fx_sulingxi_cast(_fx, _t, _a)
{
    var old_col = draw_get_color();
    var old_alpha = draw_get_alpha();
    var tier = clamp(_fx.merge_level,0,3);
    var scales = [1,1.06,1.13,1.2];
    var sc = scales[tier];
    var travel_p = min(1,_fx.timer/_fx.contact);
    var tail_p = max(0,(_fx.timer-_fx.contact)/(_fx.duration-_fx.contact));
    switch (_fx.card_id)
    {
        case 1: fx_su_fire(_fx,travel_p,tail_p,tier,sc,_a); break;
        case 2: fx_su_wind(_fx,travel_p,tail_p,tier,sc,_a); break;
        case 3: fx_su_ice(_fx,travel_p,tail_p,tier,sc,_a); break;
        case 4: fx_su_stone(_fx,_t,tier,sc,_a); break;
    }
    draw_set_alpha(old_alpha);
    draw_set_color(old_col);
}

// 两端收尖的弧线，控制点偏移决定风压和火舌的曲率。
function fx_su_arc(_x,_y,_ex,_ey,_dx,_dy,_w,_col,_a)
{
    draw_set_color(_col);
    draw_set_alpha(_a);
    var lx = _x;
    var ly = _y;
    for (var j=1;j<=12;j++)
    {
        var q=j/12;
        var bend=4*q*(1-q);
        var nx=lerp(_x,_ex,q)+_dx*bend;
        var ny=lerp(_y,_ey,q)+_dy*bend;
        draw_line_width(lx,ly,nx,ny,max(0.6,_w*sin(pi*(q-0.5/12))));
        lx=nx;
        ly=ny;
    }
}

function fx_su_fire(_f,_p,_h,_l,_s,_a)
{
    var red=make_color_rgb(229,55,18);
    var gold=make_color_rgb(255,182,44);
    var hot=make_color_rgb(255,247,177);
    var phase=_f.phase+_f.timer*0.46;
    var q=clamp((_p-0.23)/0.77,0,1);
    var u=q*(0.6+0.4*q);
    var cx=lerp(_f.sx+56,_f.tx,u);
    var cy=lerp(_f.sy-24,_f.ty,u);
    var r=23*_s*min(1,0.45+_p*3);
    if (_l==3) r*=1-0.22*max(0,1-abs(_p-0.23)*10);
    if (_p<1)
    {
        if (_l>=2 && q>0 && q<0.55)
            fx_ring(_f.sx+52,_f.sy-24,10+q*26,26+q*85,gold,_a*(0.55-q),2);
        if (_l>=2)
        for (var m=0;m<3;m++)
        {
            var oy=(m-1)*29+4*sin(phase+m);
            fx_su_arc(cx-15,cy+oy,cx-30-u*(70+m*26),cy+oy+14-30*u,0,-6,1.6,gold,_a*q*0.7);
        }
        fx_glow(cx,cy,r*2.2,red,_a*0.5);
        for (var i=0;i<7+_l*2;i++)
        {
            var w=sin(phase*0.66+i*2.4);
            var off=r*cos(i*2.4+phase*0.21)*0.76;
            var len=r*(1.2+q*(2.1+w));
            fx_su_arc(cx+9,cy+off,cx-len,cy+off+w*15-15+q*28*(1-2*u),
                0,w*10,13+i mod 4,merge_color(red,gold,i/16),_a*0.84);
        }
        draw_set_alpha(_a);
        draw_circle_color(cx,cy,r,hot,red,false);
        draw_circle_color(cx+3,cy,r*0.78,c_white,gold,false);
        if (_l>=1)
        for (var i=0;i<3;i++)
            fx_su_arc(cx+r*0.64,cy,cx-r*1.6,cy+sin(phase+i*2)*11,0,cos(phase+i*2)*14,3,hot,_a);
        if (_l==3)
        for (var side=-1;side<=1;side+=2)
        {
            var lx=cx;
            var ly=cy;
            for (var i=1;i<=24;i++)
            {
                var v=i/24;
                var nx=cx-v*121*q;
                var ny=cy+side*sin(v*10+phase)*r*(1-v*0.6);
                draw_set_color(hot);
                draw_set_alpha(_a*(1-v)*q);
                draw_line_width(lx,ly,nx,ny,3);
                lx=nx; ly=ny;
            }
        }
        for (var i=0;i<6+_l*4;i++)
        {
            var v=frac(i*0.618+_f.timer*0.08);
            if (_p<0.23) v*=1-_p/0.23;
            draw_set_color(gold);
            draw_set_alpha(_a*(1-v));
            draw_circle(cx-v*(45+q*93),cy+sin(i*17+_f.phase)*r*(1+v)-v*19,2.3-v,false);
        }
        return;
    }
    // 爆心先闪白，随后分裂成不规则的火瓣、卷焰和炽热碎屑。
    var burst=1-sqr(1-_h);
    var fire_a=_a*(1-_h);
    var ember=make_color_rgb(155,45,25);
    for (var i=0;i<9+_l;i++)
    {
        var ang=i*2.4+_f.phase;
        var q=clamp((_h-0.025*(i mod 4))*1.13,0,1);
        var reach=(26+abs(sin(i*7))*42)*_s*(1-sqr(1-q));
        var bx=cx+cos(ang)*reach;
        var by=cy+sin(ang)*reach*0.82-52*q*q;
        var rad=(16+10*abs(cos(ang*3)))*_s*(0.52+sin(pi*q))*(1-q);
        draw_set_alpha(_a*(1-q));
        draw_circle_color(bx,by,rad,merge_color(gold,red,q),ember,false);
        draw_circle_color(bx-rad*0.14,by-rad*0.2,rad*0.73,hot,red,false);
        fx_su_arc(bx,by,bx+cos(ang)*rad*1.35,by-rad*2.1,rad*sin(ang)*0.69,0,rad*0.68,gold,fire_a);
    }
    fx_glow(cx,cy,54+burst*25,gold,fire_a*0.72);
    draw_set_alpha(fire_a);
    draw_circle_color(cx,cy,33*sqr(1-_h),c_white,hot,false);
    for (var i=0;i<16+_l*5;i++)
    {
        var ang=i*2.4+_f.phase;
        var dist=burst*(55+66*abs(sin(i*7)));
        var ex=cx+cos(ang)*dist;
        var ey=cy+sin(ang)*dist+_h*_h*(i mod 3==0 ? 48 : -45);
        draw_set_alpha(_a);
        draw_set_color(merge_color(hot,red,_h));
        draw_line_width(ex,ey,ex-cos(ang)*21*(1-_h),ey-sin(ang)*21*(1-_h),1+i mod 3);
        draw_circle(ex,ey,2.3-_h*1.5,false);
    }
    if (_l>=2)
    for (var i=-2;i<=2;i++)
    {
        var drop_p=min(1,_h*1.48);
        var ex=cx+i*28*drop_p;
        var ey=lerp(cy,min(room_height-285,_f.ground_y),drop_p*drop_p);
        fx_su_arc(ex,ey,ex-i*6,ey-38*drop_p,i*3,0,6,gold,_a*(1-sqr(drop_p)));
    }
    for (var i=0;i<array_length(_f.splash);i++)
    {
        var dst=_f.splash[i];
        var v=min(1,(_f.timer-_f.contact)/12);
        var ex=lerp(cx,dst.tx,v);
        var ey=lerp(cy,dst.ty,v);
        var prev=max(0,v-(_l>=2 ? 0.22 : 0.1));
        fx_su_arc(ex,ey,lerp(cx,dst.tx,prev),lerp(cy,dst.ty,prev),0,0,6,gold,_a);
        fx_glow(ex,ey,v<1 ? 14 : 33,gold,_a*0.7);
        draw_set_alpha(_a);
        draw_circle_color(ex,ey,7,hot,red,false);
    }
}

function fx_su_wind(_f,_p,_h,_l,_s,_a)
{
    var mint=make_color_rgb(94,227,180);
    var pale=make_color_rgb(211,255,242);
    var phase=_f.phase+_f.timer*0.32;
    var cx=lerp(_f.sx+46,_f.tx,_p)+78*(1-sqr(1-_h));
    var cy=lerp(_f.sy-19,_f.ty,_p)-sin(pi*_p)*19-12*_h;
    var span=64*_s;
    var strength=_a*max(0,1-1.65*_h);
    if (_l>=2 && _p<0.8) fx_ring(_f.sx+48,_f.sy-19,9+_p*16,30+_p*56,pale,_a*(0.8-_p),2);
    if (_l==3 && _p<0.5)
    for (var j=0;j<10;j++)
    {
        var rad=(1-2*_p)*74;
        draw_set_alpha(_a*(1-2*_p));
        draw_set_color(pale);
        draw_circle(_f.sx+46+cos(j*2.4)*rad,_f.sy-19+sin(j*2.4)*rad,2,false);
    }
    if (_l==3)
    for (var side=-1;side<=1;side+=2)
    {
        var sep=side*(1-_h)*54;
        fx_su_arc(lerp(_f.sx+40,cx,_h),lerp(_f.sy,cy,_h),cx,cy,0,sep,2.5,mint,_a*0.82);
        fx_su_arc(lerp(_f.sx+50,cx,_h),lerp(_f.sy,cy,_h)+sep*0.3,cx,cy,0,sep*1.15,1,pale,_a*0.6);
    }
    if (strength>0)
    {
        for (var i=0;i<2+_l*2;i++)
        {
            var off=sin(i*17+_f.phase)*span*0.8;
            fx_su_arc(cx-14,cy+off,cx-45-_p*(59+55*cos(i*4)),cy+off+8,0,5*sin(phase+i),1.6,pale,strength*0.78);
        }
        for (var j=(_l>=2 ? 2 : 0);j>=0;j--)
        {
            var bx=cx-j*23;
            var opacity=strength/(1+j*3);
            fx_su_arc(bx-14,cy-span,bx-61,cy+span,36,0,16*_s,mint,opacity*0.52);
            fx_su_arc(bx-14,cy-span,bx-61,cy+span,43,0,4*_s,c_white,opacity);
            if (_l>=1 && j==0)
            for (var i=0;i<4;i++)
                fx_su_arc(bx-14-i*3,cy-span,bx-61,cy+span,39-i*6,sin(phase+i)*9,1.3,pale,opacity*0.8);
        }
    }
    if (_l>=1)
    for (var i=0;i<2+_l;i++)
    {
        var ang=phase+i*2.4;
        var bx=cx-30-i*17+sin(ang)*14;
        var by=cy+sin(i*7+_f.phase)*57+_h*_h*46;
        var vx=cos(ang)*9;
        var vy=sin(ang)*9;
        draw_set_alpha(_a);
        draw_set_color(make_color_rgb(87,192,109));
        draw_triangle(bx-vx,by-vy,bx+vx,by+vy,bx-vy*0.45,by+vx*0.45,false);
        draw_set_color(make_color_rgb(198,246,131));
        draw_triangle(bx-vx,by-vy,bx+vx,by+vy,bx+vy*0.32,by-vx*0.32,false);
    }
    if (_p==1)
    {
        var flash=max(0,1-_h*2)+max(0,1-abs(_f.timer-20)/4)*0.72;
        fx_su_arc(_f.tx-52,_f.ty+76,_f.tx+52,_f.ty-76,7,0,11,mint,_a*flash*0.6);
        fx_su_arc(_f.tx-52,_f.ty+76,_f.tx+52,_f.ty-76,7,0,3,c_white,_a*flash);
        for (var i=0;i<8+_l*3;i++)
        {
            var dist=(_h+0.2)*(35+i*4);
            var ang=i*3.14+sin(i)*0.42-0.92;
            var ex=_f.tx+dist*cos(ang);
            var ey=_f.ty+dist*sin(ang);
            draw_set_color(pale);
            draw_set_alpha(_a*(1-_h));
            draw_line_width(ex,ey,ex+cos(ang)*12,ey+sin(ang)*12,1.6);
        }
    }
}

function fx_su_snow(_x,_y,_r,_rot,_a)
{
    draw_set_alpha(_a);
    draw_set_color(make_color_rgb(210,247,255));
    for (var j=0;j<6;j++)
    {
        var ang=_rot+j*pi/3;
        var vx=_r*cos(ang);
        var vy=_r*sin(ang);
        draw_line_width(_x,_y,_x+vx,_y+vy,max(1,_r*0.034));
        for (var side=-1;side<=1;side+=2)
            draw_line_width(_x+vx*0.54,_y+vy*0.54,_x+vx*0.76-side*vy*0.22,_y+vy*0.76+side*vx*0.22,max(1,_r*0.025));
    }
}

function fx_su_ice(_f,_p,_h,_l,_s,_a)
{
    var deep=make_color_rgb(60,127,205);
    var blue=make_color_rgb(107,203,248);
    var frost=make_color_rgb(215,251,255);
    var cx=_f.tx;
    var cy=_f.ty;
    var floor_y=min(room_height-285,_f.ground_y);
    var fall=sqr(clamp((_p-0.34)/0.66,0,1));
    var start_y=max(96,cy-314);
    var tip=lerp(start_y+52,cy,fall);
    var phase=_f.phase+_f.timer*0.08;
    if (_l==3 && _p<0.87)
        fx_su_snow(cx,start_y,63,phase*0.25,_a*min(0.65,(0.87-_p)*2));
    for (var i=0;i<9+_l*4;i++)
    {
        var q=frac(i*0.618+_f.timer*0.019);
        var w=sin(i*27+phase*0.5);
        var bx=cx+w*(69-(_l>=2 ? 40*sin(pi*_p) : 0));
        var by=lerp(start_y,cy,fall)+q*125-62+_h*74;
        if (_l>=1 && i<4) fx_su_snow(bx,by,5+i,phase+i,_a*sin(q*pi));
        else
        {
            draw_set_alpha(_a*sin(q*pi));
            draw_set_color(frost);
            draw_circle(bx,by,1.4+i mod 3,false);
        }
    }
    if (_p<1)
    {
        var size_c=_s*min(1,0.25+_p*2.4);
        var r=22*size_c;
        var mid=tip-75*size_c;
        var top_y=mid-31*size_c;
        fx_glow(cx,mid,52,blue,_a*0.43);
        for (var side=-1;side<=1;side+=2)
        {
            fx_su_arc(cx+side*r,mid,cx+side*34,top_y-106*fall,side*9,0,12,blue,_a*fall*0.38);
            if (_l>=2)
            for (var i=0;i<3;i++)
                fx_su_arc(cx+side*(26+i*9),mid+15,cx+side*(28+i*11),top_y-(42+i*37)*fall,side*5,0,1.7,frost,_a*fall);
        }
        draw_set_alpha(_a*0.94);
        draw_triangle_color(cx-r,mid,cx,top_y,cx+r,mid,blue,c_white,deep,false);
        draw_triangle_color(cx-r,mid,cx+5,mid+14,cx,tip,frost,blue,c_white,false);
        draw_triangle_color(cx+r,mid,cx+5,mid+14,cx,tip,deep,blue,frost,false);
        draw_triangle_color(cx-r,mid,cx+r,mid,cx+5,mid+14,blue,deep,c_white,false);
        draw_set_color(c_white);
        draw_line_width(cx-r,mid,cx,tip,2);
        if (_l>=1)
        {
            draw_set_alpha(_a*0.62);
            draw_triangle_color(cx,top_y,cx+5,mid+14,cx-r,mid,c_white,frost,deep,false);
            draw_triangle_color(cx+5,mid+14,cx+r,mid,cx+3,tip-20,c_white,blue,deep,false);
            var slide=frac(_p*1.6);
            var glint_x=cx-r*(1-slide);
            var glint_y=lerp(mid,tip,slide);
            fx_su_arc(glint_x-16,glint_y,glint_x+16,glint_y,0,0,2,c_white,_a);
            fx_glow(glint_x,glint_y,12,frost,_a);
        }
        return;
    }
    fx_glow(cx,cy,54,frost,_a*sqr(1-_h));
}

function fx_su_frost_floor(cx,floor_y,_seed,_h,_l,_a)
{
    var blue=make_color_rgb(107,203,248);
    var frost=make_color_rgb(215,251,255);
    var phase=_seed+(26+22*_h)*0.08;
    var spread=1-sqr(1-_h);
    fx_ring(cx,floor_y,spread*82,spread*14,blue,_a*0.54,2);
    if (_l>=1)
    for (var i=0;i<9;i++)
    {
        var ang=i*2.4+_seed;
        var len=(_l==3 ? 103 : 58)*spread;
        var vx=cos(ang)*len;
        var vy=sin(ang)*len*0.29;
        draw_set_color(frost);
        draw_set_alpha(_a*0.86);
        draw_line_width(cx,floor_y,cx+vx,floor_y+vy,1.6);
        for (var j=1;j<=(_l==3 ? 4 : 1);j++)
        {
            var q=j*0.17;
            var branch=max(0,spread-q);
            var bx=cx+vx*q;
            var by=floor_y+vy*q;
            draw_line_width(bx,by,bx+(vx*0.31+sin(j*9)*28)*branch,by+(vy*0.3-17)*branch,1.2);
        }
    }
    if (_l>=2)
    for (var i=0;i<12;i++)
    {
        var bx=cx+cos(i*13)*spread*99;
        var by=floor_y-6-abs(sin(i+phase))*17;
        draw_set_alpha(_a*0.11);
        draw_set_color(frost);
        draw_ellipse(bx-31,by-10,bx+31,by+10,false);
    }
}

function fx_su_stone(_f,_t,_l,_s,_a)
{
    // 球面取 72° 经度。远缘朝敌人，近缘朝镜头，俯视投影露出盾面。
    var rh=_f.shield_h*0.5;
    var cy=_f.ground_y+6-rh;
    var rw=clamp(_f.shield_w*0.5,70,158);
    var cx=_f.shield_x+rw*0.25;
    var pulse=clamp((_t-0.46)/0.32,0,1);
    var sink=sqr(clamp((_t-0.8)/0.2,0,1));
    var kick=(_l>=2 ? sin(pulse*2*pi)*sqr(1-pulse)*6 : 0);
    var dark=make_color_rgb(65,45,43);
    var rock=make_color_rgb(137,92,66);
    var rim=make_color_rgb(218,159,99);
    var gold=make_color_rgb(255,198,95);
    var hot=make_color_rgb(255,242,182);
    var rows=9;
    var cols=3;
    var stride=cols+1;
    var xx=array_create((rows+1)*stride);
    var yy=array_create((rows+1)*stride);
    // 共享顶点，使相邻岩板沿同一球面拼合，内部边缘略微错落。
    for (var i=0;i<=rows;i++)
    for (var j=0;j<=cols;j++)
    {
        var idx=i*stride+j;
        var lat=pi*(i+(i==0 || i==rows ? 0 : 0.13*sin(idx*17+_f.phase)))/rows;
        var lon=degtorad(6+24*j+(j==0 || j==cols ? 0 : 4*cos(idx*11+_f.phase)));
        xx[idx]=cx+(rw+kick)*sin(lat)*cos(lon);
        yy[idx]=cy+rh*(cos(lat)+0.12*sin(lat)*sin(lon));
    }
    for (var i=0;i<rows;i++)
    for (var j=0;j<cols;j++)
    {
        var q=clamp((_t-0.021*i-0.014*j)/0.28,0,1);
        if (q<=0) continue;
        var idx=i*stride+j;
        var fall=sqr(1-q)+sink;
        var ox=fall*(1-j)*16;
        var oy=fall*(22+rh*i/rows);
        var ax=xx[idx]+ox;
        var ay=yy[idx]+oy;
        var bx=xx[idx+1]+ox;
        var by=yy[idx+1]+oy;
        var ex=xx[idx+stride+1]+ox;
        var ey=yy[idx+stride+1]+oy;
        var dx=xx[idx+stride]+ox;
        var dy=yy[idx+stride]+oy;
        var mx=(ax+bx+ex+dx)*0.25;
        var my=(ay+by+ey+dy)*0.25;
        var heat=max(0,1-abs(pulse*13-i-j-1)*0.57);
        var opacity=_a*q*(1-sink);
        var tone=merge_color(rock,rim,0.13+0.22*(2-j)+0.12*sin(idx*17+_f.phase));
        var seam=merge_color(gold,hot,heat);
        draw_set_alpha(opacity);
        draw_triangle_color(ax,ay,bx,by,mx,my,dark,rock,tone,false);
        draw_triangle_color(bx,by,ex,ey,mx,my,rock,dark,tone,false);
        draw_triangle_color(ex,ey,dx,dy,mx,my,tone,rim,tone,false);
        draw_triangle_color(dx,dy,ax,ay,mx,my,rim,rock,tone,false);
        draw_set_color(seam);
        draw_set_alpha(opacity*(0.42+heat*0.55));
        draw_line_width(ax,ay,bx,by,1.6+heat);
        draw_line_width(ax,ay,dx,dy,j==0 ? 2.7 : 1.4);
        if (j==cols-1)
        {
            draw_set_alpha(opacity);
            draw_set_color(dark);
            draw_triangle_color(bx,by,ex,ey,bx-6,by+3,rock,dark,dark,false);
            draw_triangle_color(ex,ey,ex-6,ey+3,bx-6,by+3,rock,dark,dark,false);
            draw_set_color(seam);
            draw_line_width(bx,by,ex,ey,2);
        }
        if (_l>=1 && idx mod 3!=0)
        {
            draw_set_alpha(opacity*0.85);
            draw_set_color(_l==3 ? merge_color(dark,hot,heat) : dark);
            draw_line_width(ax,ay,mx,my,1.4);
            draw_line_width(mx,my,lerp(ex,bx,0.35),lerp(ey,by,0.35),1);
        }
        if (_l>=2 && j==0)
            fx_shard3d(ax+17+sin(i*34+_t*7)*8,ay,7*_s,5,i*37+_t*120,rock,dark,rim,opacity);
        if (_l==3 && heat>0) fx_glow(ax,ay,16,gold,heat*opacity*0.74);
    }
    if (_l==3)
    {
        for (var j=0;j<32;j++)
        {
            var a0=pi*j/32;
            var a1=pi*(j+1)/32;
            var pad=9+pulse*14;
            draw_set_alpha(_a*sin(pi*pulse)*sin(a0)*0.82);
            draw_set_color(hot);
            draw_line_width(cx+(rw+pad)*sin(a0),cy+(rh+pad)*cos(a0),
                cx+(rw+pad)*sin(a1),cy+(rh+pad)*cos(a1),2);
        }
    }
    for (var j=0;j<10+_l*4;j++)
    {
        var q=frac(j*0.618+_t*0.85);
        var ang=q*pi;
        var pad=8+sin(j*31)*14;
        var bx=cx+(rw+pad)*sin(ang);
        var by=cy+(rh+pad)*cos(ang);
        draw_set_alpha(_a*sin(ang));
        draw_set_color(gold);
        draw_circle(bx,by,1+j mod 3,false);
    }
}

// 碎冰的飞行、落地、融化共用同一组轨迹，落地时不切换粒子。
function fx_su_ground(_g,_air)
{
    var old_a=draw_get_alpha();
    var old_c=draw_get_color();
    var age_f=_g.age;
    var fade=clamp((_g.life-age_f)/45,0,1);
    var cx=_g.cx;
    var gy=_g.gy;
    var seed_f=_g.phase;
    var tier=_g.tier;
    if (_g.ice)
    {
        if (!_air && age_f<22)
            fx_su_frost_floor(cx,gy,seed_f,age_f/22,tier,min(1,(22-age_f)/8));
        var blue=make_color_rgb(103,198,245);
        var frost=make_color_rgb(219,253,255);
        var deep=make_color_rgb(51,119,185);
        for (var i=0;i<10+tier*4;i++)
        {
            var ang=i*2.4+seed_f;
            var q=min(1,age_f/(15+i mod 5));
            if ((q<1)!=_air) continue;
            var bounce=clamp((age_f-15-i mod 5)/6,0,1);
            var bx=cx+cos(ang)*(39+abs(sin(i*7))*67)*(1-sqr(1-q));
            var land=gy+sin(ang)*16;
            var by=lerp(_g.cy,land,q*q)-sin(q*pi)*(27+abs(cos(ang))*42);
            if (tier>=2) by-=sin(bounce*pi)*11;
            var melt=fade*(1-0.35*q);
            var len=(8+i mod 11)*melt;
            if (q==1)
            {
                draw_set_alpha(0.26*fade);
                draw_set_color(deep);
                draw_ellipse(bx-len,land-2,bx+len,land+3,false);
            }
            var rot=lerp(i*53,360+24*sin(ang),q)+bounce*9;
            fx_shard3d(bx,by,len,(4+i mod 5)*melt,rot,blue,deep,frost,fade);
            var flash=max(0,1-abs(frac(age_f/95+i*0.618)-0.5)*22);
            if (q==1 && flash>0)
            {
                draw_set_alpha(flash*fade);
                draw_set_color(c_white);
                draw_line(bx-6,by-3,bx+6,by-3);
                draw_line(bx,by-8,bx,by+2);
            }
        }
    }
    else
    {
        var grow=1-sqr(1-clamp((age_f-3)/18,0,1));
        var rx=(tier==3 ? 165 : 128)*grow;
        var ry=rx*0.31;
        var crust=make_color_rgb(59,36,36);
        var coal=make_color_rgb(138,48,26);
        var orange=make_color_rgb(255,89,16);
        var yellow=make_color_rgb(255,214,91);
        if (grow>0)
        {
            // 沿断层铺开两侧不等宽的焦壳，分叉可越过焦土边缘。
            for (var layer_i=0;layer_i<2;layer_i++)
            for (var side=-1;side<=1;side+=2)
            {
                var lx=cx;
                var ly=gy;
                var upper=gy-ry*0.53;
                var lower=gy+ry*0.41;
                for (var j=1;j<=9;j++)
                {
                    var q=j/9;
                    var ang=seed_f+side*j*2.37;
                    var nx=cx+side*rx*(q+0.024*sin(ang))*(1+side*0.08*cos(seed_f));
                    var ny=gy+ry*(0.24*sin(ang)+0.15*cos(j*5)+side*q*0.17);
                    var wide=ry*(1-q*q);
                    var top_y=ny-wide*(0.5+0.29*sin(ang*3));
                    var bot_y=ny+wide*(0.49+0.28*cos(ang*2));
                    if (layer_i==0)
                    {
                        draw_set_alpha(fade*grow*0.88);
                        draw_triangle_color(lx,upper,lx,ly,nx,ny,crust,coal,coal,false);
                        draw_triangle_color(lx,upper,nx,top_y,nx,ny,crust,crust,coal,false);
                        draw_triangle_color(lx,lower,lx,ly,nx,ny,crust,coal,coal,false);
                        draw_triangle_color(lx,lower,nx,bot_y,nx,ny,crust,crust,coal,false);
                    }
                    else
                    {
                        var heat=0.5+0.5*sin(age_f*0.08-j*1.3+side);
                        var width_f=(1-q)*6+1;
                        draw_set_alpha(fade*grow*0.55);
                        draw_set_color(orange);
                        draw_line_width(lx,ly,nx,ny,width_f*2);
                        draw_set_alpha(fade*grow);
                        draw_set_color(merge_color(orange,yellow,heat*fade));
                        draw_line_width(lx,ly,nx,ny,width_f*0.72);
                        if (j<9 && (tier==3 || j mod 3!=0))
                        {
                            var dir=(j mod 2==0 ? -1 : 1)*side;
                            var bx=lx;
                            var by=ly;
                            var branch=ry*(0.65+0.52*abs(sin(ang)))*(1-q*0.42);
                            for (var k=1;k<=4;k++)
                            {
                                var ex=bx+grow*(side*7+sin(ang+2*k)*14);
                                var ey=by+dir*branch*(0.22+0.11*cos(ang+k));
                                draw_set_color(crust);
                                draw_line_width(bx,by,ex,ey,7-k*1.3);
                                draw_set_color(merge_color(orange,yellow,heat*fade*(1-k/5)));
                                draw_line_width(bx,by,ex,ey,4-k*0.83);
                                if (k==2)
                                {
                                    draw_line_width(ex,ey,ex-side*16*grow,ey+dir*branch*0.19,1.4);
                                    draw_line_width(ex-side*16*grow,ey+dir*branch*0.19,
                                        ex-side*21*grow,ey+dir*branch*0.46,0.85);
                                }
                                bx=ex; by=ey;
                            }
                        }
                    }
                    lx=nx; ly=ny; upper=top_y; lower=bot_y;
                }
            }
            for (var i=0;i<3+tier;i++)
            {
                var q=frac(age_f/52+i*0.618);
                var bx=cx+rx*0.7*cos(i*5+seed_f)+q*8;
                var by=gy+ry*0.4*sin(i*3)-q*q*49;
                draw_set_alpha(sin(pi*q)*fade*grow);
                draw_set_color(merge_color(yellow,orange,q));
                draw_circle(bx,by,2.4-1.6*q,false);
            }
        }
    }
    draw_set_alpha(old_a);
    draw_set_color(old_c);
}
