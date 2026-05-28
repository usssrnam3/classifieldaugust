 wOS.DynaBase:RegisterSource({
        Name = "Mixamo Movement Animations",
        Type =  WOS_DYNABASE.EXTENSION,
        Shared = "models/mixamomovement/mixamomovementanims.mdl"
    })

    hook.Add( "PreLoadAnimations", "wOS.DynaBase.MountMMA", function( gender )
        if gender != WOS_DYNABASE.SHARED then return end
        IncludeModel( "models/mixamomovement/mixamomovementanims.mdl" )
    end )