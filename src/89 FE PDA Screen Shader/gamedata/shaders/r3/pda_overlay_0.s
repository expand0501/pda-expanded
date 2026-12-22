-- PDA Expanded: screen 0 of Fatal Error 1.7.9.6 with PDA Screen Shader
function normal(shader, t_base, t_second, t_detail)
	-- vertex shader of PDA Screen Shader: it passes the data for the glass
	local pass = shader:begin("pda_overlay", "pda_overlay_0")
		:fog(true)
		:zb(true, false)
		:blend(true, blend.srcalpha, blend.invsrcalpha)
		:aref(true, 0)
		:sorting(2, true)
	-- as pda_overlay.s of Screen Space Shaders 24; engines without this method use the pass of update 23
	if pass.afterupscaling then
		pass:afterupscaling(true)
	else
		pass:distort(true)
	end
	shader:dx10texture("s_base", t_base)
	shader:dx10texture("s_pdascreen", "$user$ui")
	shader:dx10texture("s_noise_colored", "shaders\\noise_colored")
	shader:dx10texture("s_hud_rain", "fx\\hud_rain")
	shader:dx10sampler("smp_base")
end
