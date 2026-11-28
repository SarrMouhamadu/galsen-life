using UnrealBuildTool;
using System.Collections.Generic;

public class GalsenLifeV2EditorTarget : TargetRules
{
	public GalsenLifeV2EditorTarget(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Editor;
		DefaultBuildSettings = BuildSettingsVersion.V5;
		IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_5;
		ExtraModuleNames.AddRange(new string[] { "GalsenLife" });
	}
}
