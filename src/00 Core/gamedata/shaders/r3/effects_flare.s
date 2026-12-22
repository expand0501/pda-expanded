-- PDA Expanded: the game's effects_flare.s with our pixel shader instead of stub_default (sun glare fades behind a raised PDA)
function normal(shader, t_base, t_second, t_detail)
	shader:begin("effects_sun", "pdax_sun_flare")
		:blend(true, blend.srcalpha, blend.one)
		:zb(false, false)
	shader:dx10texture("s_base", t_base)
	shader:dx10texture("s_position", "$user$position")
	shader:dx10sampler("smp_base")
end
