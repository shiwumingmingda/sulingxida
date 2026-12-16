/// scr_ui
/// 战斗界面通用绘制：配色、圆角面板、按钮、血条、护甲徽章、牌堆、费用球、描边文字
/// 整套战斗 UI 共用这里的配色和画法，改风格只改这一个文件。

// ---------- 配色：墨色底 + 金色描边 + 暖白文字 ----------
#macro UI_BG_DEEP    make_color_rgb(5, 16, 29)
#macro UI_BG         make_color_rgb(10, 32, 47)
#macro UI_BG_LIGHT   make_color_rgb(22, 57, 72)
#macro UI_LINE       make_color_rgb(87, 140, 151)
#macro UI_GOLD       make_color_rgb(222, 181, 109)
#macro UI_GOLD_HI    make_color_rgb(246, 226, 172)
#macro UI_GOLD_LO    make_color_rgb(110, 84, 40)
#macro UI_TEXT       make_color_rgb(246, 241, 228)
#macro UI_TEXT_DIM   make_color_rgb(176, 202, 210)
#macro UI_HP         make_color_rgb(226, 72, 92)
#macro UI_HP_HI      make_color_rgb(255, 150, 160)
#macro UI_HP_LO      make_color_rgb(120, 30, 44)
#macro UI_ARMOR      make_color_rgb(150, 190, 236)
#macro UI_ARMOR_PHY  make_color_rgb(244, 186, 78)
#macro UI_ARMOR_MAG  make_color_rgb(172, 128, 236)
#macro UI_ENERGY     make_color_rgb(53, 205, 215)
#macro UI_ENERGY_HI  make_color_rgb(176, 234, 255)
#macro UI_ENERGY_LO  make_color_rgb(12, 68, 96)

// ---------- 基础形状 ----------

// 圆角填充：中心 _center → 边缘 _edge 的渐变（引擎按中心到边缘插值）
function ui_round_fill(_x1, _y1, _x2, _y2, _r, _center, _edge)
{
    draw_roundrect_colour_ext(_x1, _y1, _x2, _y2, _r, _r, _center, _edge, false);
}

// 圆角描边
function ui_round_line(_x1, _y1, _x2, _y2, _r, _col)
{
    draw_set_color(_col);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, _r, _r, true);
}

// 描边文字：8 方向描边后画正文；沿用当前字体与对齐方式
function ui_text(_x, _y, _str, _scale, _col, _outline_col, _outline_w)
{
    if (_outline_w > 0)
    {
        draw_set_color(_outline_col);

        for (var o = 0; o < 8; o++)
        {
            draw_text_transformed(_x + lengthdir_x(_outline_w, o * 45),
                _y + lengthdir_y(_outline_w, o * 45), _str, _scale, _scale, 0);
        }
    }

    draw_set_color(_col);
    draw_text_transformed(_x, _y, _str, _scale, _scale, 0);
    draw_set_color(c_white);
}

// 面板：投影 + 渐变底 + 金色描边 + 内侧细线
function ui_panel(_x1, _y1, _x2, _y2, _alpha)
{
    draw_set_alpha(_alpha * 0.45);
    draw_set_color(c_black);
    draw_roundrect_ext(_x1 + 3, _y1 + 6, _x2 + 3, _y2 + 6, 12, 12, false);

    draw_set_alpha(_alpha);
    ui_round_fill(_x1, _y1, _x2, _y2, 12, UI_BG_LIGHT, UI_BG_DEEP);
    draw_set_alpha(1);

    ui_round_line(_x1, _y1, _x2, _y2, 12, UI_GOLD);

    draw_set_alpha(0.35);
    ui_round_line(_x1 + 4, _y1 + 4, _x2 - 4, _y2 - 4, 9, UI_LINE);
    draw_set_alpha(1);

    draw_set_color(c_white);
}

// 全屏压暗
function ui_dim(_alpha)
{
    draw_set_alpha(_alpha);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// 标题：金色大字 + 两侧装饰线
function ui_title(_cx, _cy, _str, _scale)
{
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var w = string_width(_str) * _scale;
    var lx = w * 0.5 + 24;

    ui_text(_cx, _cy, _str, _scale, UI_GOLD_HI, UI_BG_DEEP, 2.2 * _scale);

    draw_set_color(UI_GOLD);
    draw_line_width(_cx - lx - 130, _cy, _cx - lx, _cy, 2);
    draw_line_width(_cx + lx, _cy, _cx + lx + 130, _cy, 2);

    draw_set_color(UI_GOLD_HI);
    draw_circle(_cx - lx, _cy, 4, false);
    draw_circle(_cx + lx, _cy, 4, false);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

// 提示框：深色圆角底 + 金色描边
function ui_tooltip_box(_x1, _y1, _x2, _y2)
{
    draw_set_alpha(0.50);
    draw_set_color(c_black);
    draw_roundrect_ext(_x1 + 3, _y1 + 5, _x2 + 3, _y2 + 5, 8, 8, false);

    draw_set_alpha(0.96);
    ui_round_fill(_x1, _y1, _x2, _y2, 8, make_color_rgb(28, 36, 58), UI_BG_DEEP);
    draw_set_alpha(1);

    ui_round_line(_x1, _y1, _x2, _y2, 8, UI_GOLD);
    draw_set_color(c_white);
}

// 跟随卡牌旋转的胶囊底（卡牌费用标记用）：先画大一圈的描边色，再画填充色
function ui_capsule_rotated(_cx, _cy, _hw, _hh, _angle, _fill, _line)
{
    var dx = lengthdir_x(1, _angle);
    var dy = lengthdir_y(1, _angle);
    var ox = -dy;
    var oy = dx;
    var half = max(_hw - _hh, 0);

    for (var pass = 0; pass < 2; pass++)
    {
        var hh2 = (pass == 0) ? _hh + 2 : _hh;

        draw_set_color((pass == 0) ? _line : _fill);

        draw_primitive_begin(pr_trianglefan);
        draw_vertex(_cx - dx * half + ox * hh2, _cy - dy * half + oy * hh2);
        draw_vertex(_cx + dx * half + ox * hh2, _cy + dy * half + oy * hh2);
        draw_vertex(_cx + dx * half - ox * hh2, _cy + dy * half - oy * hh2);
        draw_vertex(_cx - dx * half - ox * hh2, _cy - dy * half - oy * hh2);
        draw_primitive_end();

        draw_circle(_cx - dx * half, _cy - dy * half, hh2, false);
        draw_circle(_cx + dx * half, _cy + dy * half, hh2, false);
    }

    draw_set_color(c_white);
}

// ---------- 按钮 ----------

// 通用按钮。_kind：0 主（蓝）1 危险（红）2 确认（绿）3 中性（灰蓝）4 金
function ui_button(_x1, _y1, _x2, _y2, _label, _kind, _hover, _scale)
{
    var top, bottom, lip, line;

    switch (_kind)
    {
        case 0:
            top = make_color_rgb(74, 134, 210); bottom = make_color_rgb(40, 84, 150);
            lip = make_color_rgb(22, 46, 88); line = make_color_rgb(150, 196, 246);
            break;
        case 1:
            top = make_color_rgb(210, 94, 80); bottom = make_color_rgb(150, 52, 46);
            lip = make_color_rgb(90, 28, 28); line = make_color_rgb(246, 172, 152);
            break;
        case 2:
            top = make_color_rgb(88, 178, 122); bottom = make_color_rgb(46, 118, 80);
            lip = make_color_rgb(24, 70, 48); line = make_color_rgb(172, 236, 192);
            break;
        case 4:
            top = make_color_rgb(192, 152, 80); bottom = make_color_rgb(130, 96, 44);
            lip = make_color_rgb(76, 54, 22); line = UI_GOLD_HI;
            break;
        default:
            top = make_color_rgb(64, 78, 108); bottom = make_color_rgb(40, 50, 74);
            lip = make_color_rgb(22, 28, 44); line = make_color_rgb(130, 146, 182);
            break;
    }

    if (_hover)
    {
        top = merge_color(top, c_white, 0.22);
        bottom = merge_color(bottom, c_white, 0.14);
    }

    var r = min(10, (_y2 - _y1) * 0.5);

    // 投影
    draw_set_alpha(0.40);
    draw_set_color(c_black);
    draw_roundrect_ext(_x1 + 2, _y1 + 5, _x2 + 2, _y2 + 5, r, r, false);
    draw_set_alpha(1);

    // 下沿：露出一条深色边，形成厚度
    draw_set_color(lip);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, r, r, false);

    // 按钮面
    ui_round_fill(_x1, _y1, _x2, _y2 - 5, r, top, bottom);

    // 顶部高光
    var gloss_h = (_y2 - _y1) * 0.40;
    draw_set_alpha(0.20);
    draw_set_color(c_white);
    draw_roundrect_ext(_x1 + 4, _y1 + 2, _x2 - 4, _y1 + gloss_h,
        min(max(2, r - 4), gloss_h * 0.5), min(max(2, r - 4), gloss_h * 0.5), false);
    draw_set_alpha(1);

    // 描边
    ui_round_line(_x1, _y1, _x2, _y2, r, _hover ? UI_GOLD_HI : line);

    // 文字
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    ui_text((_x1 + _x2) * 0.5, (_y1 + _y2 - 5) * 0.5, _label, _scale, UI_TEXT, UI_BG_DEEP, 1.6 * _scale);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

// ---------- 血条与护甲 ----------

// 血条：圆角底 + 掉血残影 + 渐变填充 + 高光 + 描边
// _ratio 当前比例；_lag 残影比例（大于 _ratio 的部分显示为浅色残影）
function ui_hp_bar(_x, _y, _w, _h, _ratio, _lag)
{
    var r = _h * 0.5;
    var fw = 0;

    // 底
    draw_set_color(UI_BG_DEEP);
    draw_roundrect_ext(_x - 3, _y - 3, _x + _w + 3, _y + _h + 3, r + 3, r + 3, false);

    // 残影
    if (_lag > _ratio)
    {
        draw_set_color(make_color_rgb(250, 224, 170));
        draw_roundrect_ext(_x, _y, _x + clamp(_w * _lag, _h, _w), _y + _h, r, r, false);
    }

    // 填充
    if (_ratio > 0)
    {
        fw = clamp(_w * _ratio, _h, _w);
        ui_round_fill(_x, _y, _x + fw, _y + _h, r, UI_HP_HI, UI_HP);
    }

    // 高光
    if (fw > 16)
    {
        var gh = _h * 0.40;
        draw_set_alpha(0.32);
        draw_set_color(c_white);
        draw_roundrect_ext(_x + 4, _y + 2, _x + fw - 4, _y + gh,
            min(max(1, r - 4), (gh - 2) * 0.5), min(max(1, r - 4), (gh - 2) * 0.5), false);
        draw_set_alpha(1);
    }

    // 描边
    ui_round_line(_x - 3, _y - 3, _x + _w + 3, _y + _h + 3, r + 3, UI_LINE);
    draw_set_color(c_white);
}

// 血条中央的数字
function ui_hp_text(_cx, _cy, _hp, _max_hp)
{
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    ui_text(_cx, _cy, string(_hp) + "/" + string(_max_hp), 0.62, UI_TEXT, UI_BG_DEEP, 1.4);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// 一枚护甲徽章。_kind：0 通用 / 1 物理 / 2 魔法。返回徽章宽度
function ui_armor_chip(_x, _y, _h, _value, _kind)
{
    var col = (_kind == 0) ? UI_ARMOR : ((_kind == 1) ? UI_ARMOR_PHY : UI_ARMOR_MAG);

    draw_set_font(global.chinese_font);

    var ts = _h / 30;
    var num = string(_value);
    var w = _h + string_width(num) * ts + 4;
    var r = _h * 0.5;

    draw_set_alpha(0.92);
    ui_round_fill(_x, _y, _x + w, _y + _h, r,
        merge_color(col, UI_BG_DEEP, 0.62), merge_color(col, UI_BG_DEEP, 0.80));
    draw_set_alpha(1);
    ui_round_line(_x, _y, _x + w, _y + _h, r, col);

    // 图标：盾（通用）/ 菱形（物理）/ 四芒星（魔法）
    var ix = _x + _h * 0.5;
    var iy = _y + _h * 0.5;
    var s = _h * 0.27;

    draw_set_color(col);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex(ix, iy);

    if (_kind == 0)
    {
        draw_vertex(ix - s, iy - s);
        draw_vertex(ix + s, iy - s);
        draw_vertex(ix + s, iy + s * 0.25);
        draw_vertex(ix, iy + s * 1.2);
        draw_vertex(ix - s, iy + s * 0.25);
        draw_vertex(ix - s, iy - s);
    }
    else if (_kind == 1)
    {
        draw_vertex(ix, iy - s * 1.15);
        draw_vertex(ix + s, iy);
        draw_vertex(ix, iy + s * 1.15);
        draw_vertex(ix - s, iy);
        draw_vertex(ix, iy - s * 1.15);
    }
    else
    {
        draw_vertex(ix, iy - s * 1.25);
        draw_vertex(ix + s * 0.38, iy - s * 0.38);
        draw_vertex(ix + s * 1.25, iy);
        draw_vertex(ix + s * 0.38, iy + s * 0.38);
        draw_vertex(ix, iy + s * 1.25);
        draw_vertex(ix - s * 0.38, iy + s * 0.38);
        draw_vertex(ix - s * 1.25, iy);
        draw_vertex(ix - s * 0.38, iy - s * 0.38);
        draw_vertex(ix, iy - s * 1.25);
    }

    draw_primitive_end();

    // 数字
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    ui_text(_x + _h - 2, iy + 1, num, ts, UI_TEXT, UI_BG_DEEP, 1.2 * ts);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);

    return w;
}

// 一排护甲徽章（没有护甲时不画）。返回是否画了
function ui_armor_row(_x, _y, _h, _general, _physical, _magic)
{
    var vals = [_general, _physical, _magic];
    var cx = _x;
    var any = false;

    for (var k = 0; k < 3; k++)
    {
        if (vals[k] <= 0) continue;

        cx += ui_armor_chip(cx, _y, _h, vals[k], k) + 4;
        any = true;
    }

    return any;
}

// ---------- 牌堆 ----------

// 牌堆：叠放的卡背 + 数量角标 + 标题。_kind：0 抽牌堆 / 1 弃牌堆
function ui_pile(_cx, _cy, _count, _kind, _hover, _label)
{
    var back_hi = (_kind == 0) ? make_color_rgb(92, 140, 214) : make_color_rgb(196, 120, 112);
    var back_lo = (_kind == 0) ? make_color_rgb(16, 28, 56) : make_color_rgb(48, 26, 30);
    var hw = 36;
    var hh = 52;

    // 投影
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_roundrect_ext(_cx - hw + 6, _cy - hh + 10, _cx + hw + 6, _cy + hh + 10, 7, 7, false);
    draw_set_alpha(1);

    if (_count <= 0)
    {
        // 空牌堆：只留一个占位框
        draw_set_alpha(0.55);
        ui_round_line(_cx - hw, _cy - hh, _cx + hw, _cy + hh, 7, UI_LINE);
        draw_set_alpha(1);
    }
    else
    {
        // 牌越多叠得越厚
        var layers = min(3, 1 + ceil(_count / 6));

        for (var i = layers - 1; i >= 0; i--)
        {
            var ox = i * 4;
            var oy = i * 4;

            ui_round_fill(_cx - hw + ox, _cy - hh + oy, _cx + hw + ox, _cy + hh + oy, 7, back_hi, back_lo);
            ui_round_line(_cx - hw + ox, _cy - hh + oy, _cx + hw + ox, _cy + hh + oy, 7,
                _hover ? UI_GOLD_HI : UI_GOLD);
        }

        // 卡背内框与纹章
        draw_set_alpha(0.85);
        ui_round_line(_cx - hw + 8, _cy - hh + 8, _cx + hw - 8, _cy + hh - 8, 4, back_hi);
        draw_set_alpha(1);

        draw_set_font(global.chinese_font);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        ui_text(_cx, _cy - 14, "✦", 1.3, back_hi, back_lo, 1.5);
    }

    // 数量角标
    var bx = _cx + hw - 2;
    var by = _cy + hh - 2;

    draw_set_color(UI_BG_DEEP);
    draw_circle(bx, by, 17, false);
    draw_set_color(_hover ? UI_GOLD_HI : UI_GOLD);
    draw_circle(bx, by, 17, true);
    draw_circle(bx, by, 16, true);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    ui_text(bx, by + 1, string(_count), 0.8, UI_TEXT, UI_BG_DEEP, 1.2);

    // 标题
    ui_text(_cx, _cy - hh - 16, _label, 0.8, _hover ? UI_GOLD_HI : UI_TEXT_DIM, UI_BG_DEEP, 1.4);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

// ---------- 费用球 ----------

// 费用球：金色外环 + 蓝色球体 + 高光 + 数字 + 下方点数
function ui_energy_orb(_x, _y, _energy, _max)
{
    // 外发光
    draw_set_alpha(0.10);
    draw_set_color(UI_ENERGY);
    draw_circle(_x, _y, 62, false);
    draw_set_alpha(0.16);
    draw_circle(_x, _y, 54, false);
    draw_set_alpha(1);

    // 投影
    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_circle(_x + 2, _y + 5, 46, false);
    draw_set_alpha(1);

    // 金环
    draw_set_color(UI_GOLD_LO);
    draw_circle(_x, _y, 46, false);
    draw_set_color(UI_GOLD);
    draw_circle(_x, _y, 45, false);
    draw_set_color(UI_GOLD_HI);
    draw_circle(_x, _y, 44, true);
    draw_set_color(UI_GOLD_LO);
    draw_circle(_x, _y, 41, false);

    // 球体
    draw_circle_colour(_x, _y, 39, make_color_rgb(48, 132, 220), UI_ENERGY_LO, false);

    // 高光
    draw_set_alpha(0.55);
    draw_set_color(UI_ENERGY_HI);
    draw_ellipse(_x - 24, _y - 30, _x + 10, _y - 10, false);
    draw_set_alpha(1);

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // 数字与标题
    ui_text(_x, _y + 1, string(_energy) + "/" + string(_max), 1.4, UI_TEXT, UI_BG_DEEP, 2.2);
    ui_text(_x, _y - 62, "费用", 0.85, UI_TEXT_DIM, UI_BG_DEEP, 1.5);

    // 点数：已有的费用点亮
    var n = clamp(_max, 0, 10);
    var pip_w = 12;
    var pip_gap = 5;
    var total = n * pip_w + (n - 1) * pip_gap;

    for (var i = 0; i < n; i++)
    {
        var px = _x - total * 0.5 + i * (pip_w + pip_gap);
        var on = (i < _energy);

        draw_set_color(on ? UI_ENERGY_HI : UI_BG_DEEP);
        draw_roundrect_ext(px, _y + 54, px + pip_w, _y + 60, 3, 3, false);
        draw_set_color(on ? UI_ENERGY : UI_LINE);
        draw_roundrect_ext(px, _y + 54, px + pip_w, _y + 60, 3, 3, true);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function moon_gem(_x,_y,_r,_col){
    draw_set_color(_col);
    draw_triangle(_x-_r,_y,_x,_y-_r*1.6,_x+_r,_y,false);
    draw_triangle(_x-_r,_y,_x,_y+_r*1.6,_x+_r,_y,false);
}
function moon_scene(_spr,_shade){
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_sprite_stretched(_spr,0,0,0,room_width,room_height);
    ui_dim(_shade);
    if(variable_global_exists("moon_motion") && global.moon_motion){
        var _t=current_time*0.001;
        for(var _k=0;_k<42;_k++){
            var _px=(_k*733 mod room_width)+18*sin(_t*0.5+_k);
            var _py=room_height-((_k*439+_t*(8+_k mod 12)) mod room_height);
            draw_set_alpha(0.43+0.37*sin(_t*1.5+_k*7));
            moon_gem(_px,_py,1+_k mod 3,UI_GOLD_HI);
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}
function moon_button(_cx,_cy,_w,_h,_label,_enabled){
    var _hot=_enabled && abs(device_mouse_x_to_gui(0)-_cx)<=_w/2 && abs(device_mouse_y_to_gui(0)-_cy)<=_h/2;
    var _left=_cx-_w/2;
    var _right=_cx+_w/2;
    var _top=_cy-_h/2;
    var _bot=_cy+_h/2;
    var _ink=_enabled?(_hot?UI_GOLD_HI:UI_GOLD):UI_LINE;
    draw_set_alpha(_hot?1:0.86);
    ui_round_fill(_left,_top,_right,_bot,8,_hot?make_color_rgb(28,103,111):UI_BG_LIGHT,UI_BG_DEEP);
    draw_set_alpha(1);
    ui_round_line(_left,_top,_right,_bot,8,_ink);
    if(_hot) ui_round_line(_left+5,_top+5,_right-5,_bot-5,5,UI_GOLD_LO);
    moon_gem(_left+22,_cy,_hot?6:3,_ink);
    moon_gem(_right-22,_cy,_hot?6:3,_ink);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    ui_text(_cx,_cy,_label,_h/80,_enabled?UI_TEXT:UI_TEXT_DIM,UI_BG_DEEP,1);
}

// 每场战斗只生成一次底图，文字按当前字体与实际轮次绘制。
function ui_turn_banner_create()
{
    var surf=surface_create(800,144);
    if (!surface_exists(surf)) return -1;
    var old_col=draw_get_color();
    var old_a=draw_get_alpha();
    surface_set_target(surf);
    draw_clear_alpha(c_black,0);
    for (var side=-1;side<=1;side+=2)
    {
        for (var i=0;i<100;i++)
        {
            var u=i/100;
            var bx=400+side*i*4;
            var edge=clamp((1-u)/0.53,0,1);
            var half_h=55-12*sqr(u);
            draw_set_alpha(edge*0.96);
            draw_rectangle_color(min(bx,bx+side*4),72-half_h,max(bx,bx+side*4),72+half_h,
                UI_BG_LIGHT,UI_BG_LIGHT,UI_BG_DEEP,UI_BG_DEEP,false);
            draw_set_alpha(edge);
            draw_set_color(merge_color(UI_GOLD_HI,UI_GOLD_LO,u));
            for (var sy=-1;sy<=1;sy+=2)
                draw_line_width(bx,72+sy*half_h,bx+side*4,72+sy*half_h,1.6);
        }
        draw_set_alpha(1);
        draw_set_color(UI_GOLD);
        var tip=400+side*157;
        draw_line_color(tip,72,tip+side*139,72,UI_GOLD,UI_BG);
        for (var j=0;j<3;j++)
        {
            var dx=tip+side*(j*19);
            var r=7-j*2;
            draw_triangle_color(dx-r,72,dx,72-r,dx+r,72,UI_GOLD,UI_GOLD_HI,UI_GOLD,false);
            draw_triangle_color(dx-r,72,dx,72+r,dx+r,72,UI_GOLD,UI_GOLD_LO,UI_GOLD,false);
        }
    }
    surface_reset_target();
    var spr=sprite_create_from_surface(surf,0,0,800,144,false,false,400,72);
    surface_free(surf);
    draw_set_color(old_col);
    draw_set_alpha(old_a);
    return spr;
}

function ui_turn_banner_draw(_spr,_p,_round)
{
    var cx=room_width*0.5;
    var cy=room_height*0.36;
    var fade=clamp(min(_p/0.19,(1-_p)/0.24),0,1);
    var ease=fade*fade*(3-2*fade);
    if (_spr!=-1) draw_sprite_ext(_spr,0,cx,cy,0.80+0.20*ease,1,0,c_white,ease);
    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(ease);
    var title_scale=44/max(1,string_height("回合开始"));
    ui_text(cx,cy-13,"回 合 开 始",title_scale,UI_GOLD_HI,UI_BG_DEEP,2);
    ui_text(cx,cy+27,"第 "+string(_round)+" 回合",title_scale*0.51,UI_TEXT_DIM,UI_BG_DEEP,1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
}