#include "CityLifeIndiaCharacter.h"
#include "CityLifeIndiaVehicle.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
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
    PrimaryActorTick.bCanEverTick = false;
    bUseControllerRotationPitch = false;
    bUseControllerRotationYaw = false;
    bUseControllerRotationRoll = false;

    GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);
    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 540.0f, 0.0f);
    GetCharacterMovement()->MaxWalkSpeed = 420.0f;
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

    CameraBoom = CreateDefaultSubobject<USpringArmComponent>(TEXT("CameraBoom"));
    CameraBoom->SetupAttachment(RootComponent);
    CameraBoom->TargetArmLength = 360.0f;
    CameraBoom->TargetOffset = FVector(0.0f, 0.0f, 58.0f);
    CameraBoom->bUsePawnControlRotation = true;
    CameraBoom->bEnableCameraLag = true;
    CameraBoom->CameraLagSpeed = 12.0f;
    CameraBoom->bDoCollisionTest = true;

    FollowCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FollowCamera"));
    FollowCamera->SetupAttachment(CameraBoom, USpringArmComponent::SocketName);
    FollowCamera->bUsePawnControlRotation = false;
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

void ACityLifeIndiaCharacter::Interact()
{
    APlayerController* PlayerController = Cast<APlayerController>(Controller);
    if (!PlayerController || !GetWorld())
    {
        return;
    }

    ACityLifeIndiaVehicle* ClosestVehicle = nullptr;
    float ClosestDistance = 500.0f;
    for (TActorIterator<ACityLifeIndiaVehicle> It(GetWorld()); It; ++It)
    {
        ACityLifeIndiaVehicle* Vehicle = *It;
        if (!IsValid(Vehicle) || Vehicle->GetController())
        {
            continue;
        }

        const float Distance = FVector::Dist(GetActorLocation(), Vehicle->GetActorLocation());
        if (Distance < ClosestDistance)
        {
            ClosestDistance = Distance;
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
}
