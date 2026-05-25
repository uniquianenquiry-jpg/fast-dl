printl("LOADED Mag_drop[Vscript]" + "\n" + "By Solved/Devlos aka Timonenluca");
Convars.RegisterConvar("sv_magdrop_timetoremove", "420.0", "How fast Dropped Magazines dissappear", FCVAR_GAMEDLL);
Convars.RegisterConvar("sv_magdrop_oneinthechamber", "1" , "", FCVAR_GAMEDLL);
Convars.RegisterConvar("sv_magdrop_debug", "0" , "", FCVAR_GAMEDLL);

local Ammomodel = {
	fa_mkiii = "models/custom/vscript/mkiii/mkiiimag.mdl"
	fa_1022 = "models/custom/vscript/ruger1022/ruger1022mag.mdl"
	fa_1022_25mag = "models/custom/vscript/ruger1022/1022_25mag.mdl"
	
    fa_1911 = "models/custom/vscript/1911/1911mag.mdl"
    fa_mac10 = "models/custom/vscript/mac10/mac10mag.mdl"
	
    fa_jae700 = "models/custom/vscript/jae700/jae700mag.mdl"
    fa_sako85 = "models/custom/vscript/sako85/sako85mag.mdl"
	fa_fnfal = "models/custom/vscript/fnfal/fnfalmag.mdl"
	
    fa_m16a4 = "models/custom/vscript/m16/m16mag.mdl"
	fa_m16a4_carryhandle = "models/custom/vscript/m16/m16mag.mdl"
	
    fa_sks = "models/custom/vscript/sks/sksmag.mdl"
    fa_sks_nobayo = "models/custom/vscript/sks/sksmag.mdl"
	fa_cz858 = "models/custom/vscript/cz858/cz858mag.mdl"
	
    fa_glock17 = "models/custom/vscript/glock17/glock17mag.mdl"
    fa_m92fs = "models/custom/vscript/m92fs/m92fsmag.mdl"
	fa_mp5a3 = "models/custom/vscript/mp5/mp5mag.mdl"
}


local Ammotype = {
	fa_mkiii = "ammobox_22lr"
	fa_1022 = "ammobox_22lr"
	fa_1022_25mag = "ammobox_22lr"
	
    fa_1911 = "ammobox_45acp"
    fa_mac10 = "ammobox_45acp"
	
    fa_jae700 = "ammobox_308"
    fa_sako85 = "ammobox_308"
	fa_fnfal = "ammobox_308"
	
    fa_m16a4 = "ammobox_556"
	fa_m16a4_carryhandle = "ammobox_556"
	
    fa_sks = "ammobox_762mm"
    fa_sks_nobayo = "ammobox_762mm"
	fa_cz858 = "ammobox_762mm"
	
    fa_glock17 = "ammobox_9mm"
    fa_m92fs = "ammobox_9mm"
	fa_mp5a3 = "ammobox_9mm"
}

foreach(v in Ammomodel){
PrecacheModel(v, true);
printl("Precached: " + v);
}

function mag_drop( event )
{
	
	local player = GetPlayerByUserId(event.player_id);
	local weapon = event.weapon_classname;
	local Aweapon = player.GetActiveWeapon();
	local AweaponClass = player.GetActiveWeapon().GetClassname();
	
	local PlayerAmmo = player.GetAmmoCount(Aweapon.GetPrimaryAmmoType())
	local PlayerAmmotype = Aweapon.GetPrimaryAmmoType()
	
	local TimeToRemove = Convars.GetFloat("sv_magdrop_timetoremove")
	local OneInTheChamber = Convars.GetInt("sv_magdrop_oneinthechamber")	
	local DeBug = Convars.GetInt("sv_magdrop_debug")
	
	if(DeBug > 1 || DeBug < 0){
	Convars.SetInt("sv_magdrop_debug" , 0);
	return printl("sv_magdrop_debug can't be higher then 1 and lower then 0!");
	}
	
	if(OneInTheChamber > 1 || OneInTheChamber < 0){
	Convars.SetInt("sv_magdrop_oneinthechamber" , 1);
	return printl("sv_magdrop_OneInTheChamber can't be higher then 1 and lower then 0!");
	}
	
	if(TimeToRemove <= 0.0){
	Convars.SetFloat("sv_magdrop_timetoremove" , 420.0);
	return printl("sv_magdrop_timetoremove can't be less then 0!");
	}
	
	if(DeBug == 1)
	printl("weapon_reload" + "\n" + "Player: " + player + " weapon: " + weapon + "\n" + "clip1: " + Aweapon.Clip1() + "\n" + "clip2: " + PlayerAmmo + "\n" + "Convars.TimeToRemove: " + TimeToRemove + "\n" + "Convars.OneInTheChamber: " + OneInTheChamber + "Convars.DeBug: " + DeBug);
	
	if(AweaponClass in Ammomodel) {
	
		if(Aweapon.Clip1() >= 1) {
		local Magazine = SpawnEntityFromTable("item_ammo_box", {origin = player.GetCenter() , angles = player.GetAngles()} );
		player.SetAmmoCount(PlayerAmmotype , PlayerAmmo - Aweapon.Clip1() + OneInTheChamber) // Add the one in the Chamber back to ammo pool
		PrecacheModel(Ammomodel[weapon], true);
		Magazine.SetAmmoCount(Aweapon.Clip1() - OneInTheChamber); // One in the Chamber
		Magazine.SetAmmoType(Ammotype[weapon]);
		Magazine.SetModel(Ammomodel[weapon]);
		EntFireByHandle( Magazine , "Kill", "", TimeToRemove , player , null )
		}

	}
	
}

ListenToGameEvent("weapon_reload", mag_drop , "MagDropContext");
