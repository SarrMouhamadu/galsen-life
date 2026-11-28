#pragma once

#include "CoreMinimal.h"
#include "WheeledVehiclePawn.h"
#include "GalsenVehiclePawn.generated.h"

class USpotLightComponent;
class AGalsenCharacter;

UENUM(BlueprintType)
enum class EGalsenVehicleType : uint8
{
	Taxi,
	Clando,
	CarRapide,
	NdiagaNdiaye,
	SunuBRT,
	Police,
	SUV
};

/**
 * Véhicule Chaos (physique de suspension réelle UE5) pour Dakar :
 * - Car Rapide, Ndiaga Ndiaye, SunuBRT marqués en transport en commun (passager uniquement)
 * - Phares directionnels de nuit
 * - Klaxon qui alerte les piétons dans le cône avant (PanicDodge)
 */
UCLASS()
class GALSENLIFE_API AGalsenVehiclePawn : public AWheeledVehiclePawn
{
	GENERATED_BODY()

public:
	AGalsenVehiclePawn();

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Vehicle")
	EGalsenVehicleType VehicleType = EGalsenVehicleType::Taxi;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Vehicle")
	bool bIsPublicTransit = false;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Galsen|Lights")
	TObjectPtr<USpotLightComponent> HeadlightLeft;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Galsen|Lights")
	TObjectPtr<USpotLightComponent> HeadlightRight;

	UFUNCTION(BlueprintCallable, Category = "Galsen|Vehicle")
	void SetHeadlightsEnabled(bool bEnabled);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Vehicle")
	void HonkAndAlertPedestrians(float RangeCm = 2500.0f);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Transit")
	void BoardAsPassenger(AGalsenCharacter* Passenger);
};
