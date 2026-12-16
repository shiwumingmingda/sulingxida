var _click=mouse_check_button_pressed(mb_left);
if (keyboard_check_pressed(vk_escape) || (_click && screen_id!=0 && inside_ui(140,80,180,64))) {
    screen_id=(screen_id==3)?1:0;
    exit;
}
if (!_click) exit;
var _first=inside_ui(465,495,460,84);
var _second=inside_ui(465,615,460,84);
var _third=inside_ui(465,735,460,84);
switch(screen_id) {
case 0:
    if (_first) screen_id=1;
    if (_second) screen_id=2;
    if (_third) screen_id=4;
    break;
case 1:
    if (_first || _second) {
        training=_second;
        max_party=training?3:2;
        global.party=[];
        selected=-1;
        screen_id=3;
    }
    break;
case 2:
    if (_first) window_set_fullscreen(!window_get_fullscreen());
    if (_second) global.moon_motion=!global.moon_motion;
    if (_third) screen_id=0;
    break;
case 4:
    if (_first) game_end();
    if (_second) screen_id=0;
    break;
case 3:
    for(var _i=0;_i<4;_i++){
        if(inside_ui(654+204*_i,928,164,164)) {
            selected=_i;
            exit;
        }
    }
    if (selected>=0 && selected<3 && inside_ui(1330,635,360,76)) {
        var _idx=party_index(selected);
        if (_idx>=0) array_delete(global.party,_idx,1);
        else if(array_length(global.party)<max_party) array_push(global.party,char_objs[selected]);
        exit;
    }
    if (inside_ui(1640,928,360,86) && array_length(global.party)>0) {
        global.card_collection=build_card_pool(global.party);
        if(training) {
            room_goto(rm_dummy_setup);
            exit;
        }
        global.map_floor=1;
        global.gold=0;
        global.map=undefined;
        global.battle_count=0;
        global.go_battle=false;
        global.armor_bonus=0;
        global.party_hp=[];
        global.party_max_hp=[];
        for(var _j=0;_j<array_length(global.party);_j++){
            var _hp=character_base_max_hp(character_get_num(global.party[_j]));
            array_push(global.party_hp,_hp);
            array_push(global.party_max_hp,_hp);
        }
        room_goto(rm_map);
    }
    break;
}
