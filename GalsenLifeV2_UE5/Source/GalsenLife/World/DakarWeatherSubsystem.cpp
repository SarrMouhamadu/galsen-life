#include "World/DakarWeatherSubsystem.h"
#include "Components/DirectionalLightComponent.h"
#include "Components/ExponentialHeightFogComponent.h"
#include "Engine/DirectionalLight.h"
#include "Engine/ExponentialHeightFog.h"
#include "EngineUtils.h"

void UDakarWeatherSubsystem::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	TimeOfDayHours = FMath::Fmod(TimeOfDayHours + DeltaTime * TimeScaleHoursPerSecond, 24.0f);

	// Inclinaison solaire réaliste pour Dakar (latitude ~14.7° N)
	const float SunPitch = -FMath::Sin(((TimeOfDayHours - 6.0f) / 12.0f) * PI) * 75.0f;
	for (TActorIterator<ADirectionalLight> It(GetWorld()); It; ++It)
	{
		It->SetActorRotation(FRotator(SunPitch, -95.0f, 0.0f));
		if (UDirectionalLightComponent* LightComp = Cast<UDirectionalLightComponent>(It->GetLightComponent()))
		{
			const bool bHarmattan = (CurrentWeather == EDakarWeatherState::Harmattan);
			LightComp->SetLightColor(bHarmattan ? FLinearColor(1.0f, 0.85f, 0.65f) : FLinearColor(1.0f, 0.96f, 0.90f));
		}
		break;
	}

	// Brouillard atmosphérique Harmattan / Hivernage
	for (TActorIterator<AExponentialHeightFog> It(GetWorld()); It; ++It)
	{
		if (UExponentialHeightFogComponent* Fog = It->GetComponent())
		{
			float TargetDensity = 0.008f;
			FLinearColor FogColor(0.55f, 0.72f, 0.92f);
			if (CurrentWeather == EDakarWeatherState::Harmattan)
			{
				TargetDensity = 0.045f;
				FogColor = FLinearColor(0.84f, 0.66f, 0.42f); // Brume ocre dorée sahélienne
			}
			else if (CurrentWeather == EDakarWeatherState::PluieHivernage || CurrentWeather == EDakarWeatherState::Orage)
			{
				TargetDensity = 0.032f;
				FogColor = FLinearColor(0.35f, 0.40f, 0.48f);
			}
			Fog->SetFogDensity(FMath::FInterpTo(Fog->FogDensity, TargetDensity, DeltaTime, 1.5f));
			Fog->SetFogInscatteringColor(FogColor);
		}
		break;
	}
}

void UDakarWeatherSubsystem::SetWeather(EDakarWeatherState NewWeather)
{
	CurrentWeather = NewWeather;
}

FString UDakarWeatherSubsystem::GetWeatherWidgetText() const
{
	switch (CurrentWeather)
	{
		case EDakarWeatherState::Nuageux:        return TEXT("Nuageux - 26 C - Dakar");
		case EDakarWeatherState::Harmattan:      return TEXT("Harmattan - 33 C - Dakar");
		case EDakarWeatherState::PluieHivernage: return TEXT("Pluie (Hivernage) - 24 C - Dakar");
		case EDakarWeatherState::Orage:          return TEXT("Orage - 23 C - Dakar");
		default:                                 return TEXT("Ciel degage - 29 C - Dakar");
	}
}
