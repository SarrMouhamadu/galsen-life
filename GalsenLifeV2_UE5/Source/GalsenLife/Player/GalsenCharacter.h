#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "InputActionValue.h"
#include "GalsenCharacter.generated.h"

class USpringArmComponent;
class UCameraComponent;
class UInputMappingContext;
class UInputAction;

/**
 * Personnage principal 3e personne (compatible MetaHuman) :
 * - Enhanced Input (marche, jogging, sprint, saut, interaction)
 * - Caméra dynamique AAA (FOV adaptatif au sprint + trauma shake)
 * - Règle transport en commun : monte en passager sur bus/car rapide/Ndiaga, conduit les voitures privées
 */
UCLASS()
class GALSENLIFE_API AGalsenCharacter : public ACharacter
{
	GENERATED_BODY()

public:
	AGalsenCharacter();

	virtual void Tick(float DeltaTime) override;
	virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

	UFUNCTION(BlueprintCallable, Category = "Galsen|Camera")
	void AddCameraTrauma(float Amount);

	UFUNCTION(BlueprintCallable, Category = "Galsen|Movement")
	void SetSprinting(bool bEnable);

	// Contrôles tactiles Mobile (HUD UMG / Joystick virtuel)
	UFUNCTION(BlueprintCallable, Category = "Galsen|MobileInput")
	void TouchMove(FVector2D Axis);

	UFUNCTION(BlueprintCallable, Category = "Galsen|MobileInput")
	void TouchLook(FVector2D Delta);

	UFUNCTION(BlueprintCallable, Category = "Galsen|MobileInput")
	void TouchJump();

	UFUNCTION(BlueprintCallable, Category = "Galsen|MobileInput")
	void TouchInteract();

protected:
	virtual void BeginPlay() override;

	void Move(const FInputActionValue& Value);
	void Look(const FInputActionValue& Value);
	void StartSprint();
	void StopSprint();
	void TryInteract();

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Camera")
	TObjectPtr<USpringArmComponent> CameraBoom;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Camera")
	TObjectPtr<UCameraComponent> FollowCamera;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputMappingContext> DefaultMappingContext;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputAction> MoveAction;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputAction> LookAction;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputAction> JumpAction;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputAction> SprintAction;

	UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Input")
	TObjectPtr<UInputAction> InteractAction;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Movement")
	float WalkSpeed = 240.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Movement")
	float SprintSpeed = 620.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Camera")
	float BaseFOV = 75.0f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Galsen|Camera")
	float SprintFOV = 86.0f;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Galsen|Camera")
	float CameraTrauma = 0.0f;

	bool bIsSprinting = false;
	float TraumaTime = 0.0f;
};
