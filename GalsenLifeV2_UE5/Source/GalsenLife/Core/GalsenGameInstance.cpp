#include "Core/GalsenGameInstance.h"

void UGalsenGameInstance::AddMoney(int32 Amount, const FString& Reason)
{
	if (Amount <= 0)
	{
		return;
	}
	MoneyFCFA += Amount;
	OnNotify.Broadcast(FString::Printf(TEXT("+%d FCFA — %s"), Amount, *Reason));
}

bool UGalsenGameInstance::SpendMoney(int32 Amount)
{
	if (Amount <= 0 || MoneyFCFA < Amount)
	{
		return false;
	}
	MoneyFCFA -= Amount;
	return true;
}

void UGalsenGameInstance::AddWantedStars(int32 DeltaStars, const FString& Reason)
{
	WantedStars = FMath::Clamp(WantedStars + DeltaStars, 0, 5);
	OnNotify.Broadcast(Reason);
}

void UGalsenGameInstance::ApplyDisguise()
{
	if (WantedStars > 0)
	{
		const int32 Reduced = FMath::Min(WantedStars, 2);
		WantedStars = FMath::Max(WantedStars - 2, 0);
		OnNotify.Broadcast(FString::Printf(TEXT("Nouveau look ! La police perd ta trace (-%d etoile(s))."), Reduced));
	}
}

void UGalsenGameInstance::SleepAtHome()
{
	Energy = 100.0f;
	Health = 100.0f;
	OnNotify.Broadcast(TEXT("Bonne nuit ! Energie et sante restaurees a 100 %."));
}
