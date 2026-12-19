#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Pawn.h"
#include "CityLifeIndiaVehicle.generated.h"

class ACharacter;
class UBoxComponent;
class UCameraComponent;
class USpringArmComponent;
class UStaticMeshComponent;

UCLASS()
class CITYLIFEINDIA_API ACityLifeIndiaVehicle : public APawn
{
    GENERATED_BODY()

public:
    ACityLifeIndiaVehicle();

    virtual void Tick(float DeltaSeconds) override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void EnterDriver(ACharacter* NewDriver);

private:
    void SetThrottle(float Value);
    void SetSteering(float Value);
    void SetBrake(float Value);
    void ExitVehicle();

    UPROPERTY(VisibleAnywhere, Category = "Vehicle")
    TObjectPtr<UBoxComponent> CollisionRoot;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> BodyVisual;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> CabinVisual;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> BonnetVisual;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> WheelFrontLeft;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> WheelFrontRight;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> WheelRearLeft;

    UPROPERTY(VisibleAnywhere, Category = "Vehicle|Visual")
    TObjectPtr<UStaticMeshComponent> WheelRearRight;

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<UCameraComponent> FollowCamera;

    UPROPERTY(Transient)
    TObjectPtr<ACharacter> DriverCharacter;

    UPROPERTY(EditDefaultsOnly, Category = "Vehicle|Handling")
    float ForwardSpeedLimit = 1500.0f;

    UPROPERTY(EditDefaultsOnly, Category = "Vehicle|Handling")
    float ReverseSpeedLimit = 520.0f;

    UPROPERTY(EditDefaultsOnly, Category = "Vehicle|Handling")
    float Acceleration = 720.0f;

    UPROPERTY(EditDefaultsOnly, Category = "Vehicle|Handling")
    float TurnRate = 92.0f;

    float CurrentSpeed = 0.0f;
    float ThrottleInput = 0.0f;
    float SteeringInput = 0.0f;
    float CurrentSteering = 0.0f;
    float BrakeInput = 0.0f;
};
