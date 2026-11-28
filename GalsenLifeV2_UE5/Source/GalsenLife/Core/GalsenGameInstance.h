#pragma once

#include "CoreMinimal.h"
#include "Engine/GameInstance.h"
#include "GalsenGameInstance.generated.h"

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FOnGalsenNotify, const FString&, Message);

/**
 * État persistant du joueur (équivalent UE5 de GameState autoload) :
 * FCFA, santé, énergie, faim, indice de recherche, tenue, maison de départ.
 */
UCLASS()
class GALSENLIFE_API UGalsenGameInstance : public UGameInstance
{
	GENERATED_BODY()

public:
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Economy")
	int32 MoneyFCFA = 10000;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Stats")
	float Health = 100.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Stats")
	float Energy = 100.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Stats")
	float Hunger = 100.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Police")
	int32 WantedStars = 0;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Housing")
	FString StarterHomeId = TEXT("studio_gueule_tapee");

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Customization")
	FString CurrentOutfitCode = TEXT("bazin_or,bazin_or,kufi_bazin,court,noir,teint_ebene");

	UPROPERTY(BlueprintAssignable, Category = "Galsen|UI")
	FOnGalsenNotify OnNotify;

	UFUNCTION(BlueprintCallable, Category = "Galsen|Economy")
	void AddMoney(int32 Amount, const FString& Reason);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Economy")
	bool SpendMoney(int32 Amount);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Police")
	void AddWantedStars(int32 DeltaStars, const FString& Reason);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Police")
	void ApplyDisguise();

	UFUNCTION(BlueprintCallable, Category = "Galsen|Housing")
	void SleepAtHome();
};
