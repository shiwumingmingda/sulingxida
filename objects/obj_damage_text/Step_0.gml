if (variable_instance_exists(id, "cast_fx") && cast_fx.timer < show_at) exit;
/// obj_damage_text - Step

y -= rise_speed;
life--;

if (life <= 0)
{
    instance_destroy();
}