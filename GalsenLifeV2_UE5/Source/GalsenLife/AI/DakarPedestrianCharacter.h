#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "DakarPedestrianCharacter.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnPedestrianSpeech, const FString&, Line);

/**
 * Piéton IA vivant de Dakar (compatible MetaHuman / MassAI) :
 * - Salutations spontanées en Wolof/Français (Teranga)
 * - Esquive réflexe PanicDodge lorsqu'une voiture klaxonne ou approche
 * - Routine smartphone (WhatsApp / Wave / TikTok Dakar)
 */
UCLASS()
class GALSENLIFE_API ADakarPedestrianCharacter : public ACharacter
{
	GENERATED_BODY()

public:
	ADakarPedestrianCharacter();

	virtual void Tick(float DeltaTime) override;

	UPROPERTY(BlueprintAssignable, Category = "Galsen|AI")
	FOnPedestrianSpeech OnSpeech;

	UFUNCTION(BlueprintCallable, Category = "Galsen|AI")
	void PanicDodge(const FVector& ThreatLocation);

	UFUNCTION(BlueprintCallable, Category = "Galsen|AI")
	void SayRandomGreeting();

protected:
	float PanicCooldown = 0.0f;
	float GreetCooldown = 4.0f;
};
