#pragma once

#include "CoreMinimal.h"
#include "Subsystems/WorldSubsystem.h"
#include "DakarWeatherSubsystem.generated.h"

UENUM(BlueprintType)
enum class EDakarWeatherState : uint8
{
	Clair,
	Nuageux,
	Harmattan,
	PluieHivernage,
	Orage
};

/**
 * Sous-système météo & atmosphère de Dakar (Harmattan, Hivernage, Golden Hour Atlantique).
 * Pilote le SkyAtmosphere / ExponentialHeightFog / DirectionalLight du niveau.
 */
UCLASS()
class GALSENLIFE_API UDakarWeatherSubsystem : public UTickableWorldSubsystem
{
	GENERATED_BODY()

public:
	virtual void Tick(float DeltaTime) override;
	virtual TStatId GetStatId() const override { RETURN_QUICK_DECLARE_CYCLE_STAT(UDakarWeatherSubsystem, STATGROUP_Tickables); }

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|Weather")
	EDakarWeatherState CurrentWeather = EDakarWeatherState::Clair;

	/** Heure de la journée à Dakar (0.0 à 24.0, défaut 17.2 = Golden Hour sur la Corniche) */
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|Time")
	float TimeOfDayHours = 17.2f;

	/** 1 seconde réelle = 1 minute de jeu (identique à Galsen Life V1) */
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|Time")
	float TimeScaleHoursPerSecond = 1.0f / 60.0f;

	UFUNCTION(BlueprintCallable, Category = "Dakar|Weather")
	void SetWeather(EDakarWeatherState NewWeather);

	UFUNCTION(BlueprintPure, Category = "Dakar|Weather")
	FString GetWeatherWidgetText() const;
};
