--basically, find the model and put it into the bot

lua_run local id="zombie_poison" local _,f=debug.getupvalue(pk_pills._M.register,2) local p=f[id] if p then local b=player.CreateNextBot("PillBot") if IsValid(b) then b:SetModel(p.model) print("Modelo aplicado:",p.model) end end
