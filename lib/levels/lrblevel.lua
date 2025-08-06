LRBLevel = LRBLevel or class()

function LRBLevel:post_init()
	setup:freeflight():enable()
	setup:freeflight()._vp:set_environment(managers.environment_area:default_environment())
end
