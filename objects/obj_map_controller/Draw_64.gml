/// obj_map_controller - Draw GUI

draw_set_font(global.chinese_font);

var n = map.w * map.h;
var mmx = device_mouse_x_to_gui(0);
var mmy = device_mouse_y_to_gui(0);

// ---------- 背景 ----------
moon_scene(spr_ui_map,0.24);
var _cx=cell_x(2);
var _cy=(cell_y(0)+cell_y(n-1))*0.5;
draw_set_color(UI_GOLD_HI);
draw_set_alpha(0.24);
draw_circle(_cx,_cy,spacing*2.75,true);
draw_circle(_cx,_cy,spacing*2.79,true);
draw_set_alpha(1);
// ---------- 线路 ----------
// 所有线路：细而暗
if (show_all_lines)
{
    draw_set_alpha(0.55);
    draw_set_color(make_color_rgb(111, 157, 169));

    for (var i = 0; i < n; i++)
    {
        if (map_has_link(map, i, 1))
        {
            draw_line_width(cell_x(i), cell_y(i), cell_x(i + 1), cell_y(i + 1), 2);
        }

        if (map_has_link(map, i, 2))
        {
            draw_line_width(cell_x(i), cell_y(i), cell_x(i + map.w), cell_y(i + map.w), 2);
        }
    }

    draw_set_alpha(1);
}

// 当前视野内的线：金色主线 + 柔光
for (var i = 0; i < n; i++)
{
    if (reach[i] == -1) continue;
    if (i != map.pos && map.type[i] != NodeType.EMPTY) continue;

    for (var d = 0; d < 4; d++)
    {
        if (!map_has_link(map, i, d)) continue;

        var j = map_neighbor(map, i, d);

        draw_set_alpha(0.14);
        draw_set_color(UI_GOLD);
        draw_line_width(cell_x(i), cell_y(i), cell_x(j), cell_y(j), 10);
        draw_set_alpha(0.90);
        draw_line_width(cell_x(i), cell_y(i), cell_x(j), cell_y(j), 3);
        draw_set_alpha(1);
    }
}

// ---------- 所有格子 ----------
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var hover_i = -1;

for (var i = 0; i < n; i++)
{
    if (point_distance(mmx, mmy, cell_x(i), cell_y(i)) <= node_size * 0.6) hover_i = i;
}

for (var i = 0; i < n; i++)
{
    var px = cell_x(i);
    var py = cell_y(i);

    var can_reach = (reach[i] != -1);
    var affordable = can_reach && (reach[i] <= map.ap);
    var a = affordable ? 1 : (can_reach ? 0.4 : 0.7);
    var rad = node_size * 0.66;

    // 底座
    draw_set_alpha(affordable ? 0.92 : 0.75);
    draw_set_color(affordable ? make_color_rgb(12, 51, 65) : UI_BG_DEEP);
    draw_circle(px, py, rad, false);
    draw_set_alpha(1);

    // 外环：能到达且付得起为金色，否则为灰蓝
    draw_set_color(affordable ? UI_GOLD : UI_LINE);
    draw_circle(px, py, rad, true);

    if (affordable)
    {
        draw_set_color(UI_GOLD_HI);
        draw_circle(px, py, rad - 1, true);
    }

    if (affordable && i!=map.pos) {
        moon_gem(px-rad,py,4,UI_GOLD_HI);
        moon_gem(px+rad,py,4,UI_GOLD_HI);
    }
    // 鼠标悬停
    if (i == hover_i)
    {
        draw_set_color(UI_GOLD_HI);
        draw_circle(px, py, rad + 4, true);
        draw_circle(px, py, rad + 5, true);
    }

    draw_node_sprite(map_cell_sprite(map, i), px, py, node_size, a);

    // 到达这个格子要花的行动力
    if (can_reach && i != map.pos)
    {
        var cost_w = 30;
        var cost_h = 20;
        // 底排节点离下方横条很近：徽章不要被横条盖住
        var cost_y = min(py + rad + 2, room_height - bar_h - cost_h - 4);

        draw_set_color(UI_BG_DEEP);
        draw_roundrect_ext(px - cost_w * 0.5, cost_y, px + cost_w * 0.5, cost_y + cost_h, 6, 6, false);
        draw_set_color(affordable ? UI_GOLD : UI_HP);
        draw_roundrect_ext(px - cost_w * 0.5, cost_y, px + cost_w * 0.5, cost_y + cost_h, 6, 6, true);

        ui_text(px, cost_y + cost_h * 0.5 + 1, string(reach[i]), 0.7,
            affordable ? UI_GOLD_HI : make_color_rgb(255, 150, 150), UI_BG_DEEP, 1.2);
    }
}

// 首领先锋
for (var k = 0; k < array_length(map.pursuers); k++)
{
    var pp = map.pursuers[k].pos;
    var vx = cell_x(pp);
    var vy = cell_y(pp);

    draw_set_alpha(0.18);
    draw_set_color(UI_HP);
    draw_circle(vx, vy, node_size * 0.80, false);
    draw_set_alpha(1);

    draw_set_color(UI_HP);
    draw_circle(vx, vy, node_size * 0.60, true);
    draw_circle(vx, vy, node_size * 0.60 + 1, true);
    draw_node_sprite(spr_vanguard, vx, vy, node_size * 0.9, 1);
}

// 当前位置：金色双环 + 呼吸光圈
var cur_x = cell_x(map.pos);
var cur_y = cell_y(map.pos);
var pulse = sin(current_time * 0.004) * 3;

draw_set_alpha(0.16);
draw_set_color(UI_GOLD);
draw_circle(cur_x, cur_y, node_size * 0.86, false);
draw_set_alpha(1);

draw_set_color(UI_GOLD);
draw_circle(cur_x, cur_y, node_size * 0.60 + 4, true);
draw_circle(cur_x, cur_y, node_size * 0.60 + 5, true);
draw_set_color(UI_GOLD_HI);
draw_circle(cur_x, cur_y, node_size * 0.60 + 8 + pulse, true);

// 选中的节点：亮白金环
if (sel != -1)
{
    draw_set_color(c_white);
    draw_circle(cell_x(sel), cell_y(sel), node_size * 0.60 + 10, true);
    draw_circle(cell_x(sel), cell_y(sel), node_size * 0.60 + 11, true);
    draw_set_color(UI_GOLD_HI);
    draw_circle(cell_x(sel), cell_y(sel), node_size * 0.60 + 14, true);
}

var _base=room_height-bar_h-44;
var _names=["苏灵兮","尘","心羽","清辉"];
var _len=array_length(global.party);
ui_panel(32,_base-76-_len*78,320,_base,0.84);
draw_set_halign(fa_left);
ui_text(56,_base-38-_len*78,"同行角色",0.86,UI_GOLD_HI,UI_BG_DEEP,1);
for(var _j=0;_j<_len;_j++){
    var _y=_base-54-(_len-1-_j)*78;
    var _hp=global.party_hp[_j];
    var _maxhp=global.party_max_hp[_j];
    ui_text(56,_y,_names[character_get_num(global.party[_j])-1],0.78,UI_TEXT,UI_BG_DEEP,1);
    draw_set_halign(fa_right);
    ui_text(296,_y,string(_hp)+" / "+string(_maxhp),0.74,UI_TEXT,UI_BG_DEEP,1);
    draw_set_halign(fa_left);
    draw_set_color(UI_LINE);
    draw_line_width(56,_y+24,296,_y+24,4);
    draw_set_color(UI_ENERGY_HI);
    draw_line_width(56,_y+24,56+240*clamp(_hp/max(1,_maxhp),0,1),_y+24,4);
}
draw_set_halign(fa_center);
// ---------- 右侧：行动力 ----------
var ap_cy = bar_h + 70;
var orb_x = side_x1 + 62;

ui_panel(side_x1, bar_h + 16, side_x2, bar_h + 124, 0.87);

// 行动力球
draw_set_color(UI_GOLD_LO);
draw_circle(orb_x, ap_cy, 40, false);
draw_set_color(UI_GOLD);
draw_circle(orb_x, ap_cy, 39, false);
draw_set_color(UI_GOLD_HI);
draw_circle(orb_x, ap_cy, 38, true);
draw_set_color(UI_GOLD_LO);
draw_circle(orb_x, ap_cy, 35, false);
draw_circle_colour(orb_x, ap_cy, 33, UI_BG_LIGHT, UI_BG_DEEP, false);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
ui_text(orb_x, ap_cy + 1, string(map.ap), 1.7, UI_GOLD_HI, UI_BG_DEEP, 2.4);

draw_set_halign(fa_left);
ui_text(side_x1 + 124, ap_cy - 14, "行动力", 1.2, UI_GOLD_HI, UI_BG_DEEP, 1.8);
ui_text(side_x1 + 124, ap_cy + 22, "耗尽后进入首领战", 0.75, UI_TEXT_DIM, UI_BG_DEEP, 1.2);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------- 右侧：节点描述 ----------
var desc_y1 = bar_h + 140;
var desc_y2 = room_height - bar_h - 30;

ui_panel(side_x1, desc_y1, side_x2, desc_y2, 0.82);

// 文字换行宽度（不含缩放：文字画 0.8 倍，所以除以 0.8）
var wrap_px = (side_x2 - side_x1 - 40) / 0.8;

if (sel == -1)
{
    ui_text(side_x1 + 20, desc_y1 + 22, "探索路线", 1.1, UI_GOLD_HI, UI_BG_DEEP, 1.6);

    draw_set_color(UI_GOLD);
    draw_line_width(side_x1 + 20, desc_y1 + 60, side_x2 - 20, desc_y1 + 60, 1);

    draw_set_color(UI_TEXT_DIM);
    draw_text_transformed(side_x1 + 20, desc_y1 + 78,
        wrap_text_pixels("单击节点查看详情，再次点击前往。", wrap_px), 0.8, 0.8, 0);
}
else
{
    var t = map.type[sel];
    var rev = map.revealed[sel];
    var title = node_title(t, rev);
    var desc = node_description(t, rev);

    // 这个节点上有首领先锋
    if (map_pursuer_index_at(map, sel) != -1)
    {
        title = "首领先锋";
        desc = "每次移动2步，会追逐角色。触碰后进入战斗，先锋会在4回合之后逃跑并令你行动力-1。击败先锋可以获得1点行动力和必定带有补给品的普通战斗奖励。";
    }

    // 节点图标
    draw_node_sprite(map_cell_sprite(map, sel), side_x2 - 58, desc_y1 + 52, 68, 1);

    ui_text(side_x1 + 20, desc_y1 + 20, title, 1.4, UI_GOLD_HI, UI_BG_DEEP, 2.0);

    draw_set_color(UI_GOLD);
    draw_line_width(side_x1 + 20, desc_y1 + 66, side_x2 - 20, desc_y1 + 66, 1);

    draw_set_color(UI_TEXT);
    draw_text_transformed(side_x1 + 20, desc_y1 + 84, wrap_text_pixels(desc, wrap_px), 0.8, 0.8, 0);

    // 花费和操作提示（在面板底部，分两行）
    var cost_text = "";
    var cost_col = UI_GOLD_HI;

    if (sel == map.pos)
    {
        cost_text = "当前位置";
        cost_col = UI_TEXT_DIM;
    }
    else if (reach[sel] == -1)
    {
        cost_text = "无法到达";
        cost_col = make_color_rgb(255, 150, 150);
    }
    else if (reach[sel] > map.ap)
    {
        cost_text = "花费行动力：" + string(reach[sel]) + "\n行动力不足";
        cost_col = make_color_rgb(255, 150, 150);
    }
    else
    {
        cost_text = "花费行动力：" + string(reach[sel]) + "\n再次点击进入";
    }

    draw_set_color(UI_GOLD_LO);
    draw_line_width(side_x1 + 20, desc_y2 - 92, side_x2 - 20, desc_y2 - 92, 1);

    draw_set_color(cost_col);
    draw_text_transformed(side_x1 + 20, desc_y2 - 78, wrap_text_pixels(cost_text, wrap_px), 0.8, 0.8, 0);
}

if(sel==-1){
    var _labels=["当前位置","可前往","行动力不足","首领先锋"];
    var _cols=[UI_GOLD_HI,UI_GOLD,UI_TEXT_DIM,UI_HP];
    for(var _k=0;_k<4;_k++){
        var _yy=desc_y1+228+_k*62;
        var _xx=side_x1+46;
        draw_set_color(_cols[_k]);
        draw_circle(_xx,_yy,13,true);
        if(_k==0) draw_circle(_xx,_yy,17,true);
        if(_k==1) moon_gem(_xx+13,_yy,3,UI_GOLD_HI);
        if(_k==2) ui_text(_xx+28,_yy-14,"红色数字表示行动力不足",0.73,UI_HP_HI,UI_BG_DEEP,1);
        else ui_text(_xx+28,_yy-14,_labels[_k],0.8,UI_TEXT,UI_BG_DEEP,1);
    }
}
// ---------- 上方横条 ----------
draw_rectangle_colour(0, 0, room_width, bar_h, UI_BG, UI_BG, UI_BG_DEEP, UI_BG_DEEP, false);
draw_set_color(UI_GOLD_LO);
draw_line_width(0, bar_h, room_width, bar_h, 2);
draw_set_color(UI_GOLD);
draw_line_width(0, bar_h - 1, room_width, bar_h - 1, 1);

// 层数
var floor_text = "第 " + string(global.map_floor) + " 层";
var floor_w = string_width(floor_text) * 1.3;

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
ui_text(room_width * 0.5, bar_h * 0.5, floor_text, 1.3, UI_GOLD_HI, UI_BG_DEEP, 2.0);

draw_set_color(UI_GOLD);
draw_line_width(room_width * 0.5 - floor_w * 0.5 - 100, bar_h * 0.5, room_width * 0.5 - floor_w * 0.5 - 22, bar_h * 0.5, 1);
draw_line_width(room_width * 0.5 + floor_w * 0.5 + 22, bar_h * 0.5, room_width * 0.5 + floor_w * 0.5 + 100, bar_h * 0.5, 1);

// 金币
var gold_text = string(global.gold);
var gold_w = string_width(gold_text);
var coin_x = room_width - 30 - gold_w - 22;

draw_set_halign(fa_right);
ui_text(room_width - 30, bar_h * 0.5 + 1, gold_text, 1.0, UI_GOLD_HI, UI_BG_DEEP, 1.6);

draw_set_color(UI_GOLD_LO);
draw_circle(coin_x, bar_h * 0.5, 12, false);
draw_set_color(UI_GOLD);
draw_circle(coin_x, bar_h * 0.5, 10, false);
draw_set_color(UI_GOLD_HI);
draw_circle(coin_x, bar_h * 0.5, 5, true);

// ---------- 下方横条 ----------
draw_rectangle_colour(0, room_height - bar_h, room_width, room_height, UI_BG_DEEP, UI_BG_DEEP, UI_BG, UI_BG, false);
draw_set_color(UI_GOLD_LO);
draw_line_width(0, room_height - bar_h, room_width, room_height - bar_h, 2);
draw_set_color(UI_GOLD);
draw_line_width(0, room_height - bar_h + 1, room_width, room_height - bar_h + 1, 1);

// 三个按钮：背包 / 奇物 / 阵容（打开着的用金色）
var btn_x1 = [bag_x1, relic_x1, roster_x1];
var btn_x2 = [bag_x2, relic_x2, roster_x2];
var btn_name = ["背包", "奇物", "阵容"];
var btn_panel = ["bag", "relic", "roster"];

for (var bi = 0; bi < 3; bi++)
{
    ui_button(btn_x1[bi], bot_y1, btn_x2[bi], bot_y2, btn_name[bi], (panel == btn_panel[bi]) ? 4 : 3,
        point_in_rectangle(mmx, mmy, btn_x1[bi], bot_y1, btn_x2[bi], bot_y2), 0.95);
}

// 中间提示
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
ui_text(room_width * 0.5, room_height - bar_h * 0.5,
    (panel == "") ? "点击节点查看 · 再次点击进入" : "再次点击按钮关闭", 0.8, UI_TEXT_DIM, UI_BG_DEEP, 1.3);

// ---------- 面板（盖在两条横条之间）----------
if (panel != "")
{
    var py1 = bar_h + 2;
    var py2 = room_height - bar_h - 2;

    draw_set_alpha(0.97);
    draw_rectangle_colour(0, py1, room_width, py2,
        make_color_rgb(24, 32, 52), make_color_rgb(24, 32, 52), UI_BG_DEEP, UI_BG_DEEP, false);
    draw_set_alpha(1);

    // 背包：容量 = 当前角色数量 × 3 格
    if (panel == "bag")
    {
        var slot_n = array_length(global.party) * 3;

        ui_title(room_width * 0.5, py1 + 46, "背包（容量 " + string(slot_n) + " 格）", 1.4);

        var slot_size = 90;
        var slot_gap = 16;
        var slot_cols = min(slot_n, 6);
        var slot_rows = ceil(slot_n / max(slot_cols, 1));
        var slot_x0 = (room_width - (slot_cols * (slot_size + slot_gap) - slot_gap)) * 0.5;
        var slot_y0 = py1 + 130;

        for (var si = 0; si < slot_n; si++)
        {
            var sx = slot_x0 + (si mod slot_cols) * (slot_size + slot_gap);
            var sy = slot_y0 + (si div slot_cols) * (slot_size + slot_gap);

            draw_set_alpha(0.85);
            ui_round_fill(sx, sy, sx + slot_size, sy + slot_size, 10, UI_BG_LIGHT, UI_BG_DEEP);
            draw_set_alpha(1);
            ui_round_line(sx, sy, sx + slot_size, sy + slot_size, 10, UI_LINE);
            draw_set_alpha(0.35);
            ui_round_line(sx + 8, sy + 8, sx + slot_size - 8, sy + slot_size - 8, 6, UI_LINE);
            draw_set_alpha(1);
        }
    }

    // 奇物：暂时没有内容
    if (panel == "relic")
    {
        ui_title(room_width * 0.5, py1 + 46, "奇物", 1.4);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        ui_text(room_width * 0.5, py1 + 140, "（暂时没有奇物）", 1.0, UI_TEXT_DIM, UI_BG_DEEP, 1.6);
    }

    // 阵容：上面是角色头像和血量，下面是目前所有的卡牌
    if (panel == "roster")
    {
        ui_title(room_width * 0.5, py1 + 40, "阵容", 1.4);

        var pc = array_length(global.party);
        var av_size = 110;
        var av_gap = 260;
        var av_x0 = room_width * 0.5 - (pc - 1) * av_gap * 0.5;
        var av_cy = py1 + 104 + av_size * 0.5;
        var av_rad = av_size * 0.5 + 6;
        var hp_y = av_cy + av_rad + 10;

        for (var ai = 0; ai < pc; ai++)
        {
            var ax = av_x0 + ai * av_gap;
            var cnum = character_get_num(global.party[ai]);
            var av_spr = character_avatar_sprite(cnum);
            if (av_spr == -1) av_spr = object_get_sprite(global.party[ai]);

            // 头像底座
            draw_set_alpha(0.92);
            draw_set_color(UI_BG_DEEP);
            draw_circle(ax, av_cy, av_rad, false);
            draw_set_alpha(1);
            draw_set_color(UI_GOLD);
            draw_circle(ax, av_cy, av_rad, true);
            draw_set_color(UI_GOLD_HI);
            draw_circle(ax, av_cy, av_rad - 1, true);

            if (av_spr != -1)
            {
                draw_node_sprite(av_spr, ax, av_cy, av_size, 1);
            }

            // 血条
            var hp_now = global.party_hp[ai];
            var hp_max = global.party_max_hp[ai];
            var hp_ratio = clamp(hp_now / max(hp_max, 1), 0, 1);

            ui_hp_bar(ax - 70, hp_y, 140, 16, hp_ratio, hp_ratio);
            ui_hp_text(ax, hp_y + 8, hp_now, hp_max);
        }

        // 所有卡牌：选一个能放下全部卡牌的最大尺寸
        var card_n = array_length(roster_cards);

        if (card_n > 0)
        {
            var area_w = room_width - 80;
            var area_y = hp_y + 16 + 22;
            var area_h = py2 - 44 - area_y;

            var spr0 = roster_cards[0].sprite_index;
            var aspect = sprite_get_height(spr0) / sprite_get_width(spr0);

            var best_w = 0;
            var best_cols = 1;

            for (var cc = 1; cc <= card_n; cc++)
            {
                var rows_try = ceil(card_n / cc);
                var w_try = min(area_w / cc - 10, (area_h / rows_try - 10) / aspect);

                if (w_try > best_w)
                {
                    best_w = w_try;
                    best_cols = cc;
                }
            }

            var cw = best_w;
            var ch = cw * aspect;
            var grid_w = best_cols * (cw + 10) - 10;
            var grid_x0 = (room_width - grid_w) * 0.5;

            for (var ki = 0; ki < card_n; ki++)
            {
                var inst = roster_cards[ki];

                if (!instance_exists(inst)) continue;

                var kcx = grid_x0 + (ki mod best_cols) * (cw + 10) + cw * 0.5;
                var kcy = area_y + (ki div best_cols) * (ch + 10) + ch * 0.5;

                var kspr = inst.sprite_index;
                var ks = cw / sprite_get_width(kspr);
                var kdx = kcx - (sprite_get_width(kspr)  * 0.5 - sprite_get_xoffset(kspr)) * ks;
                var kdy = kcy - (sprite_get_height(kspr) * 0.5 - sprite_get_yoffset(kspr)) * ks;

                draw_sprite_ext(kspr, 0, kdx, kdy, ks, ks, 0, c_white, 1);
                card_draw_text(inst, kspr, kdx, kdy, ks, ks, 0);
            }
        }
    }
}

// 提示（最后 30 帧渐隐）
if (tip_timer > 0)
{
    var tip_a = clamp(tip_timer / 30, 0, 1);
    var tip_w = string_width(tip_text) * 0.9 + 56;
    var tip_cx = room_width * 0.5;
    var tip_cy = room_height - bar_h - 36;

    draw_set_font(global.chinese_font);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_alpha(tip_a * 0.94);
    ui_round_fill(tip_cx - tip_w * 0.5, tip_cy - 22, tip_cx + tip_w * 0.5, tip_cy + 22, 8,
        make_color_rgb(78, 26, 34), UI_BG_DEEP);
    draw_set_alpha(tip_a);
    ui_round_line(tip_cx - tip_w * 0.5, tip_cy - 22, tip_cx + tip_w * 0.5, tip_cy + 22, 8, UI_HP);
    draw_set_alpha(1);

    ui_text(tip_cx, tip_cy, tip_text, 0.9, make_color_rgb(255, 170, 170), UI_BG_DEEP, 1.5);
}

// 恢复默认设置
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
