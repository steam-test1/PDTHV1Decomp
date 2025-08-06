require("core/lib/setups/CoreLoadingSetup")
require("lib/utils/LightLoadingScreenGuiScript")
LightLoadingSetup = LightLoadingSetup or class(CoreLoadingSetup)

function LightLoadingSetup:init()
	local camera = Scene:create_camera()
	LoadingViewport:set_camera(camera)
	self._gui_wrapper = LightLoadingScreenGuiScript:new(Scene:gui(), arg.res, -1, arg.layer, arg.is_win32)
end

function LightLoadingSetup:update(t, dt)
	self._gui_wrapper:update(-1, dt)
end

setup = setup or LightLoadingSetup:new()
setup:make_entrypoint()
