require("core/lib/setups/CoreLoadingSetup")
require("lib/utils/LevelLoadingScreenGuiScript")
LevelLoadingSetup = LevelLoadingSetup or class(CoreLoadingSetup)

function LevelLoadingSetup:init()
	local camera = Scene:create_camera()
	LoadingViewport:set_camera(camera)
	print(SoundDevice)
	self._gui_wrapper = LevelLoadingScreenGuiScript:new(Scene:gui(), arg.res, -1, arg.layer)
end

function LevelLoadingSetup:update(t, dt)
	self._gui_wrapper:update(-1, t, dt)
end

setup = setup or LevelLoadingSetup:new()
setup:make_entrypoint()
