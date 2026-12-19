#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "CityLifeIndiaCharacter.generated.h"

class UCameraComponent;
class USpringArmComponent;
class UStaticMeshComponent;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    ACityLifeIndiaCharacter();

    virtual void Tick(float DeltaSeconds) override;

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
    void Interact();
    void SprintPressed();
    void SprintReleased();

public:
    float GetCurrentStamina() const;
    float GetMaximumStamina() const;

private:

private:
    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<UCameraComponent> FollowCamera;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> TorsoVisual;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> HeadVisual;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> LeftLegVisual;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> RightLegVisual;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> LeftArmVisual;

    UPROPERTY(VisibleAnywhere, Category = "Character Visual")
    TObjectPtr<UStaticMeshComponent> RightArmVisual;

    float WalkCycleTime = 0.0f;
    float CurrentStamina = 100.0f;
    float MaximumStamina = 100.0f;
    float SprintDrainPerSecond = 28.0f;
    float StaminaRecoveryPerSecond = 20.0f;
    float SprintWalkSpeed = 700.0f;
    float NormalWalkSpeed = 430.0f;
    bool bSprintRequested = false;
};
