if not MouseIsOver then
    function MouseIsOver(region,...)
        return region and region:IsMouseOver(...)
    end
end
