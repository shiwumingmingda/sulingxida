draw_set_font(global.chinese_font);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
moon_scene(spr_ui_bg,screen_id==3?0.59:0.1);
if(screen_id!=0) moon_button(140,80,180,64,"返回",true);
if(screen_id!=3){
    var _titles=["肉  鸽","模式选择","选  项","","退出游戏"];
    var _items=[["开始游戏","选  项","退出游戏"],["正常模式","训练模式","敬请期待"],
        [window_get_fullscreen()?"全屏显示    开":"全屏显示    关",global.moon_motion?"界面流光    开":"界面流光    关","完成"],[],
        ["确认退出","取消"]];
    draw_set_font(global.moon_title_font);
    ui_text(465,295,_titles[screen_id],screen_id==0?1.25:0.8,UI_GOLD_HI,UI_BG_DEEP,3);
    draw_set_font(global.chinese_font);
    draw_set_color(UI_GOLD);
    draw_line(220,392,710,392);
    moon_gem(465,392,8,UI_GOLD_HI);
    for(var _i=0;_i<array_length(_items[screen_id]);_i++)
        moon_button(465,495+120*_i,460,84,_items[screen_id][_i],screen_id!=1 || _i!=2);
    if(screen_id==1) ui_text(465,840,"正常模式  1 至 2 人     /     训练模式  1 至 3 人",0.82,UI_TEXT,UI_BG_DEEP,2);
} else {
    var _count=array_length(global.party);
    ui_title(960,80,training?"训练模式   /   选择角色":"正常模式   /   选择角色",1.1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    if(selected<0){
        ui_text(960,450,"点击下方头像查看角色",1.45,UI_GOLD_HI,UI_BG_DEEP,3);
        ui_text(960,524,"选择一至"+(training?"三":"两")+"名角色，按入队顺序出战",0.92,UI_TEXT,UI_BG_DEEP,2);
    } else {
        var _spr=portraits[selected];
        var _sw=sprite_get_width(_spr);
        var _sh=sprite_get_height(_spr);
        var _sc=min(670/_sw,640/_sh);
        draw_set_color(UI_GOLD);
        draw_set_alpha(0.42);
        draw_circle(550,455,310,true);
        draw_circle(550,455,318,true);
        draw_set_alpha(1);
        if(selected==3) ui_panel(254,127,846,783,1);
        draw_sprite_ext(_spr,0,550-_sw*_sc/2+sprite_get_xoffset(_spr)*_sc,455-_sh*_sc/2+sprite_get_yoffset(_spr)*_sc,_sc,_sc,0,c_white,1);
        ui_panel(940,190,1720,720,0.91);
        draw_set_font(global.moon_title_font);
        ui_text(1330,285,hero_names[selected],0.66,UI_TEXT,UI_BG_DEEP,2);
        draw_set_font(global.chinese_font);
        ui_title(1330,380,"天  赋",0.92);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        ui_text(1330,490,gifts[selected],0.93,UI_TEXT,UI_BG_DEEP,1);
        var _in=party_index(selected)>=0;
        moon_button(1330,635,360,76,selected==3?"暂未开放":(_in?"移出队伍":(_count>=max_party?"队伍已满":"加入队伍")),selected<3 && (_in || _count<max_party));
    }
    ui_panel(42,805,1878,1050,0.94);
    ui_text(292,904,"出战队伍",1.07,UI_GOLD_HI,UI_BG_DEEP,1);
    ui_text(292,962,string(_count)+"   /   "+string(max_party),1,UI_TEXT,UI_BG_DEEP,1);
    for(var _j=0;_j<4;_j++){
        var _x=654+204*_j;
        var _f=faces[_j];
        var _pos=party_index(_j);
        var _lit=selected==_j || inside_ui(_x,928,164,164);
        ui_round_fill(_x-82,846,_x+82,1010,6,UI_LINE,UI_BG);
        draw_sprite_part_ext(portraits[_j],0,_f[0],_f[1],_f[2],_f[2],_x-78,850,156/_f[2],156/_f[2],c_white,_lit || _pos>=0?1:0.76);
        ui_round_line(_x-82,846,_x+82,1010,6,_lit?UI_GOLD_HI:(_pos>=0?UI_ENERGY:UI_LINE));
        if(selected==_j) moon_gem(_x,830,7,UI_GOLD_HI);
        if(_pos>=0){
            draw_set_color(UI_BG);
            draw_circle(_x+62,990,22,false);
            ui_text(_x+62,990,string(_pos+1),0.9,UI_ENERGY_HI,UI_BG_DEEP,1);
        }
    }
    moon_button(1640,928,360,86,training?"确认并设置木桩":"确认出发",_count>0);
}
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
