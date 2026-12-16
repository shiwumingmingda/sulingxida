display_set_gui_size(room_width,room_height);
randomize();
if (!variable_global_exists("chinese_font"))
    global.chinese_font=font_add("QingNiaoHuaGuangJianMeiHei-2.ttf",24,false,false,32,65535);
if (!variable_global_exists("moon_motion")) global.moon_motion=true;
if (!variable_global_exists("moon_title_font"))
    global.moon_title_font=font_add("QingNiaoHuaGuangJianMeiHei-2.ttf",78,false,false,32,65535);
char_objs=[obj_character_1,obj_character_2,obj_character_3,obj_character_4];
portraits=[Spr_sulingxi,Spr_chen,Spr_xinyu,spr_ui_qing];
faces=[[78,40,117],[110,57,115],[89,10,111],[598,95,300]];
hero_names=["苏灵兮","尘","心羽","清辉"];
gifts=["每隔两回合，发现一张初始牌。","每回合可用星光抵扣一次专属牌的费用。","每打出一张攻击牌，获得一层血色。\n每积累六层，消耗六层并失去两点体力，\n从三张特殊剑招中选择一张。","天赋尚未开放。"];
global.party=[];
global.card_collection=undefined;
global.dummy_mode=false;
global.dummy_enemy_setup=[MonsterId.DUMMY,-1,-1];
screen_id=0;
training=false;
max_party=2;
selected=-1;
if (variable_global_exists("moon_back") && global.moon_back) {
    global.moon_back=false;
    screen_id=3;
    training=true;
    max_party=3;
    global.party=global.moon_saved;
}
party_index=function(_i) {
    for(var _j=0;_j<array_length(global.party);_j++)
        if(global.party[_j]==char_objs[_i]) return _j;
    return -1;
};
inside_ui=function(_cx,_cy,_w,_h) {
    return abs(device_mouse_x_to_gui(0)-_cx)<=_w/2 && abs(device_mouse_y_to_gui(0)-_cy)<=_h/2;
};
