#include "CityLifeIndiaCharacter.h"
#include "CityLifeIndiaVehicle.h"
#include "CityLifeIndiaMissionDirector.h"
#include "CityLifeIndiaInteractionPoint.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Engine/Engine.h"
#include "EngineUtils.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "Components/InputComponent.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaCharacter::ACityLifeIndiaCharacter()
{
    PrimaryActorTick.bCanEverTick = true;
    bUseControllerRotationPitch = false;
    bUseControllerRotationYaw = false;
    bUseControllerRotationRoll = false;

    GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);
    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 720.0f, 0.0f);
    GetCharacterMovement()->MaxWalkSpeed = 430.0f;
    GetCharacterMovement()->MaxAcceleration = 1350.0f;
    GetCharacterMovement()->BrakingDecelerationWalking = 1550.0f;
    GetCharacterMovement()->GroundFriction = 8.0f;
    GetCharacterMovement()->bUseSeparateBrakingFriction = true;
    GetCharacterMovement()->JumpZVelocity = 460.0f;
    GetCharacterMovement()->AirControl = 0.28f;

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigureVisual = [this, &CubeFinder, &MaterialFinder](UStaticMeshComponent* Visual, const FVector& Location, const FVector& Scale, const FLinearColor& Color)
    {
        Visual->SetupAttachment(RootComponent);
        if (CubeFinder.Succeeded()) { Visual->SetStaticMesh(CubeFinder.Object); }
        Visual->SetRelativeLocation(Location);
        Visual->SetRelativeScale3D(Scale);
        Visual->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Visual->SetCastShadow(true);
        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* DynamicMaterial = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (DynamicMaterial)
            {
                DynamicMaterial->SetVectorParameterValue(TEXT("Color"), Color);
                DynamicMaterial->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Visual->SetMaterial(0, DynamicMaterial);
            }
        }
    };

    TorsoVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunTorso"));
    ConfigureVisual(TorsoVisual, FVector(0.0f, 0.0f, -4.0f), FVector(0.36f, 0.25f, 0.55f), FLinearColor(0.12f, 0.25f, 0.48f));
    HeadVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunHead"));
    ConfigureVisual(HeadVisual, FVector(0.0f, 0.0f, 43.0f), FVector(0.18f, 0.18f, 0.18f), FLinearColor(0.62f, 0.39f, 0.25f));
    LeftLegVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunLeftLeg"));
    ConfigureVisual(LeftLegVisual, FVector(0.0f, -15.0f, -62.0f), FVector(0.13f, 0.14f, 0.34f), FLinearColor(0.10f, 0.12f, 0.17f));
    RightLegVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunRightLeg"));
    ConfigureVisual(RightLegVisual, FVector(0.0f, 15.0f, -62.0f), FVector(0.13f, 0.14f, 0.34f), FLinearColor(0.10f, 0.12f, 0.17f));

    LeftArmVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunLeftArm"));
    ConfigureVisual(LeftArmVisual, FVector(-5.0f, -34.0f, 5.0f), FVector(0.14f, 0.14f, 0.38f), FLinearColor(0.62f, 0.39f, 0.25f));
    RightArmVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ArjunRightArm"));
    ConfigureVisual(RightArmVisual, FVector(-5.0f, 34.0f, 5.0f), FVector(0.14f, 0.14f, 0.38f), FLinearColor(0.62f, 0.39f, 0.25f));

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength = 345.0f;
    CameraBoom->TargetOffset = FVector(0.0f, 0.0f, 62.0f);
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 16.0f;
    CameraBoom->CameraLagMaxDistance = 32.0f;
    CameraBoom->bEnableCameraRotationLag = true;
    CameraBoom->CameraRotationLagSpeed = 16.0f;
    CameraBoom->bDoCollisionTest = true;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;
    FollowCamera->FieldOfView = 86.0f;
}

void ACityLifeIndiaCharacter::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    const bool bMovingOnFoot = GetCharacterMovement()->IsMovingOnGround() && GetVelocity().Size2D() > 35.0f;
    const bool bCanSprintNow = bSprintRequested && bMovingOnFoot && CurrentStamina > 0.0f;

    if (bCanSprintNow)
    {
        CurrentStamina = FMath::Max(0.0f, CurrentStamina - SprintDrainPerSecond * DeltaSeconds);
        GetCharacterMovement()->MaxWalkSpeed = SprintWalkSpeed;
        if (CurrentStamina <= 0.0f)
        {
            bSprintRequested = false;
        }
    }
    else
    {
        GetCharacterMovement()->MaxWalkSpeed = NormalWalkSpeed;
        CurrentStamina = FMath::Min(MaximumStamina, CurrentStamina + StaminaRecoveryPerSecond * DeltaSeconds);
    }

    const float HorizontalSpeed = GetVelocity().Size2D();
    const bool bWalking = GetCharacterMovement()->IsMovingOnGround() && HorizontalSpeed > 12.0f;
    const float SpeedBlend = bWalking ? FMath::Clamp(HorizontalSpeed / 260.0f, 0.0f, 1.25f) : 0.0f;
    if (bWalking)
    {
        WalkCycleTime += DeltaSeconds * (6.5f + SpeedBlend * 4.0f);
    }

    const float TargetSwing = bWalking ? FMath::Sin(WalkCycleTime) * 24.0f * SpeedBlend : 0.0f;
    const float OppositeSwing = -TargetSwing;
    const float CurrentLegPitch = LeftLegVisual->GetRelativeRotation().Pitch;
    const float CurrentRightLegPitch = RightLegVisual->GetRelativeRotation().Pitch;
    const float CurrentLeftArmPitch = LeftArmVisual->GetRelativeRotation().Pitch;
    const float CurrentRightArmPitch = RightArmVisual->GetRelativeRotation().Pitch;

    LeftLegVisual->SetRelativeRotation(FRotator(FMath::FInterpTo(CurrentLegPitch, TargetSwing, DeltaSeconds, 12.0f), 0.0f, 0.0f));
    RightLegVisual->SetRelativeRotation(FRotator(FMath::FInterpTo(CurrentRightLegPitch, OppositeSwing, DeltaSeconds, 12.0f), 0.0f, 0.0f));
    LeftArmVisual->SetRelativeRotation(FRotator(FMath::FInterpTo(CurrentLeftArmPitch, OppositeSwing * 0.72f, DeltaSeconds, 10.0f), 0.0f, 0.0f));
    RightArmVisual->SetRelativeRotation(FRotator(FMath::FInterpTo(CurrentRightArmPitch, TargetSwing * 0.72f, DeltaSeconds, 10.0f), 0.0f, 0.0f));
}

void ACityLifeIndiaCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis(TEXT("MoveForward"), this, &ACityLifeIndiaCharacter::MoveForward);
    PlayerInputComponent->BindAxis(TEXT("MoveRight"), this, &ACityLifeIndiaCharacter::MoveRight);
    PlayerInputComponent->BindAxis(TEXT("Turn"), this, &ACityLifeIndiaCharacter::Turn);
    PlayerInputComponent->BindAxis(TEXT("LookUp"), this, &ACityLifeIndiaCharacter::LookUp);
    PlayerInputComponent->BindAction(TEXT("Interact"), IE_Pressed, this, &ACityLifeIndiaCharacter::Interact);
    PlayerInputComponent->BindAction(TEXT("Sprint"), IE_Pressed, this, &ACityLifeIndiaCharacter::SprintPressed);
    PlayerInputComponent->BindAction(TEXT("Sprint"), IE_Released, this, &ACityLifeIndiaCharacter::SprintReleased);
}

void ACityLifeIndiaCharacter::MoveForward(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
    {
        AddMovementInput(FRotationMatrix(Controller->GetControlRotation()).GetUnitAxis(EAxis::X), Value);
    }
}

void ACityLifeIndiaCharacter::MoveRight(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
    {
        AddMovementInput(FRotationMatrix(Controller->GetControlRotation()).GetUnitAxis(EAxis::Y), Value);
    }
}

void ACityLifeIndiaCharacter::Turn(float Value) { AddControllerYawInput(Value); }
void ACityLifeIndiaCharacter::LookUp(float Value) { AddControllerPitchInput(Value); }

void ACityLifeIndiaCharacter::SprintPressed()
{
    bSprintRequested = true;
}

void ACityLifeIndiaCharacter::SprintReleased()
{
    bSprintRequested = false;
}

float ACityLifeIndiaCharacter::GetCurrentStamina() const
{
    return CurrentStamina;
}

float ACityLifeIndiaCharacter::GetMaximumStamina() const
{
    return MaximumStamina;
}

void ACityLifeIndiaCharacter::Interact()
{
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController || !GetWorld())
    {
        return;
    }

    // Mission locations require an explicit E interaction instead of silently advancing on proximity.
    for (TActorIterator<ACityLifeIndiaMissionDirector> It(GetWorld()); It; ++It)
    {
        if (IsValid(*It) && (*It)->TryInteract(this))
        {
            return;
        }
    }

    // Nearby shop counters and town residents take priority over entering a parked car.
    ACityLifeIndiaInteractionPoint* ClosestInteraction = nullptr;
    float ClosestInteractionDistance = 260.0f;
    for (TActorIterator<ACityLifeIndiaInteractionPoint> It(GetWorld()); It; ++It)
    {
        ACityLifeIndiaInteractionPoint* Interaction = *It;
        if (!IsValid(Interaction))
        {
            continue;
        }

        const float Distance = FVector::Dist2D(GetActorLocation(), Interaction->GetActorLocation());
        if (Distance < ClosestInteractionDistance)
        {
            ClosestInteractionDistance = Distance;
            ClosestInteraction = Interaction;
        }
    }

    if (ClosestInteraction)
    {
        ClosestInteraction->Interact(this);
        return;
    }

    ACityLifeIndiaVehicle* ClosestVehicle = nullptr;
    float ClosestVehicleDistance = 500.0f;
    for (TActorIterator<ACityLifeIndiaVehicle> It(GetWorld()); It; ++It)
    {
        ACityLifeIndiaVehicle* Vehicle = *It;
        if (!IsValid(Vehicle) || Vehicle->GetController())
        {
            continue;
        }

        const float Distance = FVector::Dist(GetActorLocation(), Vehicle->GetActorLocation());
        if (Distance < ClosestVehicleDistance)
        {
            ClosestVehicleDistance = Distance;
            ClosestVehicle = Vehicle;
        }
    }

    if (ClosestVehicle)
    {
        ClosestVehicle->EnterDriver(this);
        SetActorHiddenInGame(true);
        SetActorEnableCollision(false);
        GetCharacterMovement()->DisableMovement();
        PlayerController->Possess(ClosestVehicle);
    }
    else if (GEngine)
    {
        GEngine->AddOnScreenDebugMessage(-1, 2.0f, FColor::Silver, TEXT("No interaction nearby. Move closer to a mission marker, person or shop."));
    }
}
