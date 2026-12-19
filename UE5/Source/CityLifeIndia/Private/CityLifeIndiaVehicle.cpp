#include "CityLifeIndiaVehicle.h"

#include "Camera/CameraComponent.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Character.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaVehicle::ACityLifeIndiaVehicle()
{
    PrimaryActorTick.bCanEverTick = true;
    AutoPossessPlayer = EAutoReceiveInput::Disabled;

    CollisionRoot = CreateDefaultSubobject<UBoxComponent>(TEXT("VehicleCollision"));
    SetRootComponent(CollisionRoot);
    CollisionRoot->SetBoxExtent(FVector(165.0f, 78.0f, 48.0f));
    CollisionRoot->SetCollisionProfileName(TEXT("BlockAll"));
    CollisionRoot->SetSimulatePhysics(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CylinderFinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigureVisual = [this, &MaterialFinder](UStaticMeshComponent* Component, UStaticMesh* Mesh, const FVector& Location, const FVector& Scale, const FRotator& Rotation, const FLinearColor& Color)
    {
        Component->SetupAttachment(CollisionRoot);
        if (Mesh) { Component->SetStaticMesh(Mesh); }
        Component->SetRelativeLocation(Location);
        Component->SetRelativeRotation(Rotation);
        Component->SetRelativeScale3D(Scale);
        Component->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Component->SetCastShadow(true);
        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* DynamicMaterial = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (DynamicMaterial)
            {
                DynamicMaterial->SetVectorParameterValue(TEXT("Color"), Color);
                DynamicMaterial->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Component->SetMaterial(0, DynamicMaterial);
            }
        }
    };

    BodyVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("VehicleBody"));
    ConfigureVisual(BodyVisual, CubeFinder.Succeeded() ? CubeFinder.Object : nullptr, FVector(0.0f, 0.0f, -2.0f), FVector(1.95f, 0.86f, 0.34f), FRotator::ZeroRotator, FLinearColor(0.72f, 0.12f, 0.07f));

    CabinVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("VehicleCabin"));
    ConfigureVisual(CabinVisual, CubeFinder.Succeeded() ? CubeFinder.Object : nullptr, FVector(-18.0f, 0.0f, 34.0f), FVector(0.92f, 0.72f, 0.43f), FRotator::ZeroRotator, FLinearColor(0.12f, 0.22f, 0.28f));

    BonnetVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("VehicleBonnet"));
    ConfigureVisual(BonnetVisual, CubeFinder.Succeeded() ? CubeFinder.Object : nullptr, FVector(82.0f, 0.0f, 18.0f), FVector(0.62f, 0.84f, 0.18f), FRotator::ZeroRotator, FLinearColor(0.78f, 0.16f, 0.09f));

    const UStaticMesh* WheelMesh = CylinderFinder.Succeeded() ? CylinderFinder.Object : nullptr;
    const FLinearColor WheelColor(0.025f, 0.028f, 0.032f);
    WheelFrontLeft = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("WheelFrontLeft"));
    ConfigureVisual(WheelFrontLeft, const_cast<UStaticMesh*>(WheelMesh), FVector(102.0f, -78.0f, -25.0f), FVector(0.25f, 0.13f, 0.25f), FRotator(90.0f, 0.0f, 0.0f), WheelColor);
    WheelFrontRight = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("WheelFrontRight"));
    ConfigureVisual(WheelFrontRight, const_cast<UStaticMesh*>(WheelMesh), FVector(102.0f, 78.0f, -25.0f), FVector(0.25f, 0.13f, 0.25f), FRotator(90.0f, 0.0f, 0.0f), WheelColor);
    WheelRearLeft = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("WheelRearLeft"));
    ConfigureVisual(WheelRearLeft, const_cast<UStaticMesh*>(WheelMesh), FVector(-102.0f, -78.0f, -25.0f), FVector(0.25f, 0.13f, 0.25f), FRotator(90.0f, 0.0f, 0.0f), WheelColor);
    WheelRearRight = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("WheelRearRight"));
    ConfigureVisual(WheelRearRight, const_cast<UStaticMesh*>(WheelMesh), FVector(-102.0f, 78.0f, -25.0f), FVector(0.25f, 0.13f, 0.25f), FRotator(90.0f, 0.0f, 0.0f), WheelColor);

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("VehicleCameraBoom"));
    CameraBoom->SetupAttachment(CollisionRoot);
    CameraBoom->SetRelativeLocation(FVector(-15.0f, 0.0f, 92.0f));
    CameraBoom->TargetArmLength = 535.0f;
    CameraBoom->TargetOffset = FVector(0.0f, 0.0f, 12.0f);
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 12.0f;
    CameraBoom->CameraLagMaxDistance = 48.0f;
    CameraBoom->bEnableCameraRotationLag = true;
    CameraBoom->CameraRotationLagSpeed = 18.0f;
    CameraBoom->bDoCollisionTest = true;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("VehicleFollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;
    FollowCamera->FieldOfView = 90.0f;
}

void ACityLifeIndiaVehicle::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis(TEXT("VehicleThrottle"), this, &ACityLifeIndiaVehicle::SetThrottle);
    PlayerInputComponent->BindAxis(TEXT("VehicleSteer"), this, &ACityLifeIndiaVehicle::SetSteering);
    PlayerInputComponent->BindAxis(TEXT("VehicleBrake"), this, &ACityLifeIndiaVehicle::SetBrake);
    PlayerInputComponent->BindAxis(TEXT("Turn"), this, &APawn::AddControllerYawInput);
    PlayerInputComponent->BindAxis(TEXT("LookUp"), this, &APawn::AddControllerPitchInput);
    PlayerInputComponent->BindAction(TEXT("Interact"), IE_Pressed, this, &ACityLifeIndiaVehicle::ExitVehicle);
}

void ACityLifeIndiaVehicle::SetThrottle(float Value)
{
    ThrottleInput = FMath::Clamp(Value, -1.0f, 1.0f);
}

void ACityLifeIndiaVehicle::SetSteering(float Value)
{
    SteeringInput = FMath::Clamp(Value, -1.0f, 1.0f);
}

void ACityLifeIndiaVehicle::SetBrake(float Value)
{
    BrakeInput = FMath::Clamp(Value, 0.0f, 1.0f);
}

void ACityLifeIndiaVehicle::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (FMath::Abs(ThrottleInput) > KINDA_SMALL_NUMBER)
    {
        CurrentSpeed += ThrottleInput * Acceleration * DeltaSeconds;
    }
    else
    {
        CurrentSpeed = FMath::FInterpTo(CurrentSpeed, 0.0f, DeltaSeconds, 1.35f);
    }

    if (BrakeInput > KINDA_SMALL_NUMBER)
    {
        CurrentSpeed = FMath::FInterpTo(CurrentSpeed, 0.0f, DeltaSeconds, 7.0f * BrakeInput);
    }

    CurrentSpeed = FMath::Clamp(CurrentSpeed, -ReverseSpeedLimit, ForwardSpeedLimit);
    CurrentSteering = FMath::FInterpTo(CurrentSteering, SteeringInput, DeltaSeconds, 7.5f);

    if (FMath::Abs(CurrentSpeed) > 5.0f && FMath::Abs(CurrentSteering) > KINDA_SMALL_NUMBER)
    {
        const float SpeedRatio = FMath::Clamp(FMath::Abs(CurrentSpeed) / ForwardSpeedLimit, 0.08f, 1.0f);
        const float DirectionSign = CurrentSpeed >= 0.0f ? 1.0f : -1.0f;
        AddActorLocalRotation(FRotator(0.0f, CurrentSteering * TurnRate * SpeedRatio * DirectionSign * DeltaSeconds, 0.0f));
    }

    const float FrontWheelYaw = CurrentSteering * 24.0f;
    WheelFrontLeft->SetRelativeRotation(FRotator(90.0f, FrontWheelYaw, 0.0f));
    WheelFrontRight->SetRelativeRotation(FRotator(90.0f, FrontWheelYaw, 0.0f));
    const float WheelSpin = CurrentSpeed * DeltaSeconds * 1.68f;
    WheelFrontLeft->AddLocalRotation(FRotator(0.0f, 0.0f, WheelSpin));
    WheelFrontRight->AddLocalRotation(FRotator(0.0f, 0.0f, WheelSpin));
    WheelRearLeft->AddLocalRotation(FRotator(0.0f, 0.0f, WheelSpin));
    WheelRearRight->AddLocalRotation(FRotator(0.0f, 0.0f, WheelSpin));

    if (FMath::Abs(CurrentSpeed) > 1.0f)
    {
        FHitResult Hit;
        AddActorLocalOffset(FVector(CurrentSpeed * DeltaSeconds, 0.0f, 0.0f), true, &Hit);
        if (Hit.bBlockingHit)
        {
            CurrentSpeed = 0.0f;
        }
    }
}

void ACityLifeIndiaVehicle::EnterDriver(ACharacter* NewDriver)
{
    DriverCharacter = NewDriver;
    CurrentSpeed = 0.0f;
    ThrottleInput = 0.0f;
    SteeringInput = 0.0f;
    CurrentSteering = 0.0f;
    BrakeInput = 0.0f;
}

void ACityLifeIndiaVehicle::ExitVehicle()
{
    APlayerController* PlayerController = Cast<APlayerController>(GetController());
    ACharacter* Character = DriverCharacter.Get();
    if (!PlayerController || !IsValid(Character))
    {
        return;
    }

    const FVector ExitLocation = GetActorLocation() + GetActorRightVector() * 250.0f + FVector(0.0f, 0.0f, 48.0f);
    Character->SetActorLocation(ExitLocation, false, nullptr, ETeleportType::TeleportPhysics);
    Character->SetActorHiddenInGame(false);
    Character->SetActorEnableCollision(true);
    Character->GetCharacterMovement()->SetMovementMode(MOVE_Walking);
    DriverCharacter = nullptr;
    CurrentSpeed = 0.0f;
    ThrottleInput = 0.0f;
    SteeringInput = 0.0f;
    CurrentSteering = 0.0f;
    BrakeInput = 0.0f;
    PlayerController->Possess(Character);
}
