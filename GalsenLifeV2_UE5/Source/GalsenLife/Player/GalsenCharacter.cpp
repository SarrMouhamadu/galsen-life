#include "Player/GalsenCharacter.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/Controller.h"
#include "GameFramework/SpringArmComponent.h"
#include "Vehicles/GalsenVehiclePawn.h"
#include "EngineUtils.h"

AGalsenCharacter::AGalsenCharacter()
{
	PrimaryActorTick.bCanEverTick = true;

	GetCapsuleComponent()->InitCapsuleSize(38.0f, 92.0f);

	bUseControllerRotationPitch = false;
	bUseControllerRotationYaw = false;
	bUseControllerRotationRoll = false;

	GetCharacterMovement()->bOrientRotationToMovement = true;
	GetCharacterMovement()->RotationRate = FRotator(0.0f, 540.0f, 0.0f);
	GetCharacterMovement()->JumpZVelocity = 480.0f;
	GetCharacterMovement()->AirControl = 0.3f;
	GetCharacterMovement()->MaxWalkSpeed = WalkSpeed;

	CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
	CameraBoom->SetupAttachment(RootComponent);
	CameraBoom->TargetArmLength = 360.0f;
	CameraBoom->SocketOffset = FVector(0.0f, 55.0f, 65.0f);
	CameraBoom->bUsePawnControlRotation = true;
	CameraBoom->bEnableCameraLag = true;
	CameraBoom->CameraLagSpeed = 12.0f;

	FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
	FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
	FollowCamera->bUsePawnControlRotation = false;
	FollowCamera->FieldOfView = BaseFOV;
}

void AGalsenCharacter::BeginPlay()
{
	Super::BeginPlay();

	if (APlayerController* PC = Cast<APlayerController>(Controller))
	{
		if (UEnhancedInputLocalPlayerSubsystem* Subsys = ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(PC->GetLocalPlayer()))
		{
			if (DefaultMappingContext)
			{
				Subsys->AddMappingContext(DefaultMappingContext, 0);
			}
		}
	}
}

void AGalsenCharacter::Tick(float DeltaTime)
{
	Super::Tick(DeltaTime);

	// FOV dynamique basé sur la vitesse réelle au sol (pas de bug sur une variable décorrélée)
	const float GroundSpeed = GetVelocity().Size2D();
	const float Alpha = FMath::Clamp((GroundSpeed - WalkSpeed) / FMath::Max(1.0f, SprintSpeed - WalkSpeed), 0.0f, 1.0f);
	const float TargetFOV = FMath::Lerp(BaseFOV, SprintFOV, Alpha);
	FollowCamera->SetFieldOfView(FMath::FInterpTo(FollowCamera->FieldOfView, TargetFOV, DeltaTime, 6.0f));

	// Trauma shake cinématique
	if (CameraTrauma > 0.0f)
	{
		CameraTrauma = FMath::Max(0.0f, CameraTrauma - DeltaTime * 1.6f);
		TraumaTime += DeltaTime * 32.0f;
		const float Shake = CameraTrauma * CameraTrauma;
		const float OffY = (FMath::Sin(TraumaTime * 1.3f) + FMath::Cos(TraumaTime * 0.7f)) * 8.0f * Shake;
		const float OffZ = (FMath::Cos(TraumaTime * 1.1f) + FMath::Sin(TraumaTime * 0.9f)) * 6.0f * Shake;
		FollowCamera->SetRelativeLocation(FVector(0.0f, OffY, OffZ));
	}
	else if (!FollowCamera->GetRelativeLocation().IsNearlyZero())
	{
		FollowCamera->SetRelativeLocation(FMath::VInterpTo(FollowCamera->GetRelativeLocation(), FVector::ZeroVector, DeltaTime, 10.0f));
	}
}

void AGalsenCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
	Super::SetupPlayerInputComponent(PlayerInputComponent);

	if (UEnhancedInputComponent* EIC = Cast<UEnhancedInputComponent>(PlayerInputComponent))
	{
		if (MoveAction)
		{
			EIC->BindAction(MoveAction, ETriggerEvent::Triggered, this, &AGalsenCharacter::Move);
		}
		if (LookAction)
		{
			EIC->BindAction(LookAction, ETriggerEvent::Triggered, this, &AGalsenCharacter::Look);
		}
		if (JumpAction)
		{
			EIC->BindAction(JumpAction, ETriggerEvent::Started, this, &ACharacter::Jump);
			EIC->BindAction(JumpAction, ETriggerEvent::Completed, this, &ACharacter::StopJumping);
		}
		if (SprintAction)
		{
			EIC->BindAction(SprintAction, ETriggerEvent::Started, this, &AGalsenCharacter::StartSprint);
			EIC->BindAction(SprintAction, ETriggerEvent::Completed, this, &AGalsenCharacter::StopSprint);
		}
		if (InteractAction)
		{
			EIC->BindAction(InteractAction, ETriggerEvent::Started, this, &AGalsenCharacter::TryInteract);
		}
	}
}

void AGalsenCharacter::AddCameraTrauma(float Amount)
{
	CameraTrauma = FMath::Clamp(CameraTrauma + Amount, 0.0f, 1.0f);
}

void AGalsenCharacter::SetSprinting(bool bEnable)
{
	bIsSprinting = bEnable;
	GetCharacterMovement()->MaxWalkSpeed = bIsSprinting ? SprintSpeed : WalkSpeed;
}

void AGalsenCharacter::TouchMove(FVector2D Axis)
{
	if (Controller != nullptr && !Axis.IsNearlyZero())
	{
		const FRotator YawRot(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
		const FVector ForwardDir = FRotationMatrix(YawRot).GetUnitAxis(EAxis::X);
		const FVector RightDir = FRotationMatrix(YawRot).GetUnitAxis(EAxis::Y);
		AddMovementInput(ForwardDir, Axis.Y);
		AddMovementInput(RightDir, Axis.X);
		// Auto-sprint quand le joystick tactile est poussé à fond (> 90 %)
		SetSprinting(Axis.Size() > 0.90f);
	}
	else if (bIsSprinting)
	{
		SetSprinting(false);
	}
}

void AGalsenCharacter::TouchLook(FVector2D Delta)
{
	if (Controller != nullptr)
	{
		AddControllerYawInput(Delta.X);
		AddControllerPitchInput(Delta.Y);
	}
}

void AGalsenCharacter::TouchJump()
{
	Jump();
}

void AGalsenCharacter::TouchInteract()
{
	TryInteract();
}

void AGalsenCharacter::Move(const FInputActionValue& Value)
{
	const FVector2D Axis = Value.Get<FVector2D>();
	if (Controller != nullptr && !Axis.IsNearlyZero())
	{
		const FRotator YawRot(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
		const FVector ForwardDir = FRotationMatrix(YawRot).GetUnitAxis(EAxis::X);
		const FVector RightDir = FRotationMatrix(YawRot).GetUnitAxis(EAxis::Y);
		AddMovementInput(ForwardDir, Axis.Y);
		AddMovementInput(RightDir, Axis.X);
	}
}

void AGalsenCharacter::Look(const FInputActionValue& Value)
{
	const FVector2D Axis = Value.Get<FVector2D>();
	if (Controller != nullptr)
	{
		AddControllerYawInput(Axis.X);
		AddControllerPitchInput(Axis.Y);
	}
}

void AGalsenCharacter::StartSprint() { SetSprinting(true); }
void AGalsenCharacter::StopSprint() { SetSprinting(false); }

void AGalsenCharacter::TryInteract()
{
	// Recherche du véhicule le plus proche dans un rayon de 4 m
	AGalsenVehiclePawn* ClosestVeh = nullptr;
	float BestDistSq = FMath::Square(400.0f);
	for (TActorIterator<AGalsenVehiclePawn> It(GetWorld()); It; ++It)
	{
		const float DistSq = FVector::DistSquared(GetActorLocation(), It->GetActorLocation());
		if (DistSq < BestDistSq)
		{
			BestDistSq = DistSq;
			ClosestVeh = *It;
		}
	}

	if (ClosestVeh)
	{
		if (ClosestVeh->bIsPublicTransit)
		{
			// Transport en commun (Car Rapide, Ndiaga, Bus, BRT) : le joueur monte en PASSAGER sans conduire
			ClosestVeh->BoardAsPassenger(this);
		}
		else if (APlayerController* PC = Cast<APlayerController>(Controller))
		{
			PC->Possess(ClosestVeh);
		}
	}
}
