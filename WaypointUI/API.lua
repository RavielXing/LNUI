
local env = select(2, ...)
WaypointUIAPI = WaypointUIAPI or {}

do 
    local MapPin = env.modules:Await("@\\MapPin")
    WaypointUIAPI.Navigation = {
        IsUserNavigationTracked   = MapPin.IsUserNavigationTracked,
        IsUserNavigationFlagged   = MapPin.IsUserNavigationFlagged,
        IsPathStepWaypointTracked = MapPin.IsPathStepWaypointTracked,

        ClearDestination          = MapPin.ClearDestination,
        ClearUserNavigation       = MapPin.ClearUserNavigation,
        ClearPin                  = MapPin.ClearPin,
        ClearAllPins              = MapPin.ClearAllPins,

        GetUserNavigation         = MapPin.GetUserNavigation,
        GetPin                    = MapPin.GetPin,
        GetAllPins                = MapPin.GetAllPins,

        NewUserNavigation         = MapPin.NewUserNavigation,
        NewPin                    = MapPin.NewPin
    }
end

do 
    local Setting = env.modules:Await("@\\Settings")
    WaypointUIAPI_OpenSettingsUI = Setting.OpenSettingsUI
    WaypointUIAPI.OpenSettingsUI = Setting.OpenSettingsUI
end
