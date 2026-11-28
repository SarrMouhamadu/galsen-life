#include "Vehicles/GalsenVehiclePawn.h"
#include "AI/DakarPedestrianCharacter.h"
#include "Player/GalsenCharacter.h"
#include "Components/SpotLightComponent.h"
#include "EngineUtils.h"

AGalsenVehiclePawn::AGalsenVehiclePawn()
{
	HeadlightLeft = CreateDefaultSubobject<USpotLightComponent>(TEXT("HeadlightLeft"));
	HeadlightLeft->SetupAttachment(RootComponent);
	HeadlightLeft->SetRelativeLocation(FVector(210.0f, -65.0f, 75.0f));
	HeadlightLeft->Intensity = 80000.0f;
	HeadlightLeft->AttenuationRadius = 4000.0f;
	HeadlightLeft->OuterConeAngle = 42.0f;
	HeadlightLeft->SetLightColor(FLinearColor(1.0f, 0.96f, 0.88f));
	HeadlightLeft->SetVisibility(false);

	HeadlightRight = CreateDefaultSubobject<USpotLightComponent>(TEXT("HeadlightRight"));
	HeadlightRight->SetupAttachment(RootComponent);
	HeadlightRight->SetRelativeLocation(FVector(210.0f, 65.0f, 75.0f));
	HeadlightRight->Intensity = 80000.0f;
	HeadlightRight->AttenuationRadius = 4000.0f;
	HeadlightRight->OuterConeAngle = 42.0f;
	HeadlightRight->SetLightColor(FLinearColor(1.0f, 0.96f, 0.88f));
	HeadlightRight->SetVisibility(false);
}

void AGalsenVehiclePawn::SetHeadlightsEnabled(bool bEnabled)
{
	if (HeadlightLeft) { HeadlightLeft->SetVisibility(bEnabled); }
	if (HeadlightRight) { HeadlightRight->SetVisibility(bEnabled); }
}

void AGalsenVehiclePawn::HonkAndAlertPedestrians(float RangeCm)
{
	const FVector MyLoc = GetActorLocation();
	const FVector Forward = GetActorForwardVector().GetSafeNormal2D();
	const float RangeSq = RangeCm * RangeCm;

	for (TActorIterator<ADakarPedestrianCharacter> It(GetWorld()); It; ++It)
	{
		FVector ToPed = It->GetActorLocation() - MyLoc;
		ToPed.Z = 0.0f;
		const float DistSq = ToPed.SizeSquared();
		if (DistSq > 2500.0f && DistSq < RangeSq)
		{
			if (FVector::DotProduct(Forward, ToPed.GetSafeNormal()) > 0.35f)
			{
				It->PanicDodge(MyLoc);
			}
		}
	}
}

void AGalsenVehiclePawn::BoardAsPassenger(AGalsenCharacter* Passenger)
{
	if (!Passenger)
	{
		return;
	}
	// Attache le personnage dans l'habitacle sans transférer la conduite (règle Galsen Life)
	Passenger->AttachToActor(this, FAttachmentTransformRules::SnapToTargetNotIncludingScale);
	Passenger->SetActorRelativeLocation(FVector(-40.0f, 0.0f, 95.0f));
	Passenger->SetActorEnableCollision(false);
}
