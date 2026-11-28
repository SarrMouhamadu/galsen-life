#include "AI/DakarPedestrianCharacter.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Kismet/GameplayStatics.h"

ADakarPedestrianCharacter::ADakarPedestrianCharacter()
{
	PrimaryActorTick.bCanEverTick = true;
	GetCharacterMovement()->MaxWalkSpeed = 145.0f;
}

void ADakarPedestrianCharacter::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	if (PanicCooldown > 0.0f)
	{
		PanicCooldown -= DeltaTime;
		if (PanicCooldown <= 0.0f)
		{
			GetCharacterMovement()->MaxWalkSpeed = 145.0f;
		}
		return;
	}

	if (GreetCooldown > 0.0f)
	{
		GreetCooldown -= DeltaTime;
	}
	else if (ACharacter* PlayerChar = UGameplayStatics::GetPlayerCharacter(this, 0))
	{
		if (FVector::DistSquared(GetActorLocation(), PlayerChar->GetActorLocation()) < FMath::Square(280.0f))
		{
			GreetCooldown = FMath::FRandRange(25.0f, 50.0f);
			SayRandomGreeting();
		}
	}
}

void ADakarPedestrianCharacter::PanicDodge(const FVector& ThreatLocation)
{
	if (PanicCooldown > 0.0f)
	{
		return;
	}
	PanicCooldown = 2.0f;
	GetCharacterMovement()->MaxWalkSpeed = 360.0f;

	static const TArray<FString> Exclamations = {
		TEXT("Attentiooon !"),
		TEXT("Yow, dangay dof ?!"),
		TEXT("Wouy, bul ma daan !"),
		TEXT("Regarde devant toi !")
	};
	OnSpeech.Broadcast(Exclamations[FMath::RandRange(0, Exclamations.Num() - 1)]);

	FVector Away = (GetActorLocation() - ThreatLocation).GetSafeNormal2D();
	if (Away.IsNearlyZero())
	{
		Away = GetActorRightVector();
	}
	LaunchCharacter(Away * 320.0f + FVector(0.0f, 0.0f, 120.0f), false, false);
}

void ADakarPedestrianCharacter::SayRandomGreeting()
{
	static const TArray<FString> Greetings = {
		TEXT("Asalaa maalekum !"),
		TEXT("Nanga def !"),
		TEXT("Salam mon frere !"),
		TEXT("Mba jam rekk ?"),
		TEXT("Na nga fanaane ?")
	};
	OnSpeech.Broadcast(Greetings[FMath::RandRange(0, Greetings.Num() - 1)]);
}
