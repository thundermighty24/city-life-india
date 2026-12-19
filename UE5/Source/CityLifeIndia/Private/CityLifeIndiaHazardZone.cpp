#include "CityLifeIndiaHazardZone.h"

#include "CityLifeIndiaPlayerState.h"
#include "Components/BoxComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Controller.h"
#include "GameFramework/Pawn.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "TimerManager.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaHazardZone::ACityLifeIndiaHazardZone()
{
    PrimaryActorTick.bCanEverTick = false;

    DamageVolume = CreateDefaultSubobject<UBoxComponent>(TEXT("DamageVolume"));
    SetRootComponent(DamageVolume);
    DamageVolume->SetBoxExtent(FVector(260.0f, 165.0f, 135.0f));
    DamageVolume->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    DamageVolume->SetCollisionObjectType(ECC_WorldDynamic);
    DamageVolume->SetCollisionResponseToAllChannels(ECR_Ignore);
    DamageVolume->SetCollisionResponseToChannel(ECC_Pawn, ECR_Overlap);
    DamageVolume->SetGenerateOverlapEvents(true);

    WarningMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("WarningMarker"));
    WarningMarker->SetupAttachment(DamageVolume);
    WarningMarker->SetRelativeLocation(FVector(0.0f, 0.0f, 7.0f));
    WarningMarker->SetRelativeScale3D(FVector(2.6f, 1.65f, 0.08f));
    WarningMarker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
    WarningMarker->SetCastShadow(false);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> MarkerMesh(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    if (MarkerMesh.Succeeded())
    {
        WarningMarker->SetStaticMesh(MarkerMesh.Object);
    }

    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MarkerMaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));
    if (MarkerMaterialFinder.Succeeded())
    {
        WarningMaterial = UMaterialInstanceDynamic::Create(MarkerMaterialFinder.Object, this);
        if (WarningMaterial)
        {
            WarningMaterial->SetVectorParameterValue(TEXT("Color"), FLinearColor(0.78f, 0.12f, 0.05f));
            WarningMaterial->SetVectorParameterValue(TEXT("BaseColor"), FLinearColor(0.78f, 0.12f, 0.05f));
            WarningMarker->SetMaterial(0, WarningMaterial);
        }
    }
}

void ACityLifeIndiaHazardZone::BeginPlay()
{
    Super::BeginPlay();

    DamageVolume->OnComponentBeginOverlap.AddDynamic(this, &ACityLifeIndiaHazardZone::HandleDamageBeginOverlap);
    DamageVolume->OnComponentEndOverlap.AddDynamic(this, &ACityLifeIndiaHazardZone::HandleDamageEndOverlap);
}

void ACityLifeIndiaHazardZone::HandleDamageBeginOverlap(
    UPrimitiveComponent* OverlappedComponent,
    AActor* OtherActor,
    UPrimitiveComponent* OtherComp,
    int32 OtherBodyIndex,
    bool bFromSweep,
    const FHitResult& SweepResult)
{
    APawn* OverlappingPawn = Cast<APawn>(OtherActor);
    if (!IsValid(OverlappingPawn))
    {
        return;
    }

    TargetPawn = OverlappingPawn;
    bZeroHealthWarningShown = false;

    AController* EnteringController = OverlappingPawn->GetController();
    ACityLifeIndiaPlayerState* EnteringPlayerState = EnteringController
        ? Cast<ACityLifeIndiaPlayerState>(EnteringController->PlayerState)
        : nullptr;
    if (EnteringPlayerState)
    {
        EnteringPlayerState->RaiseWantedLevel(1);
    }

    if (GEngine)
    {
        GEngine->AddOnScreenDebugMessage(-1, 5.0f, FColor::Red, TEXT("RESTRICTED HARBOUR: Unsafe entry! Wanted level raised. Leave the area to let the alert cool down."));
    }

    ApplyDamagePulse();
    GetWorldTimerManager().SetTimer(
        DamageTimer,
        this,
        &ACityLifeIndiaHazardZone::ApplyDamagePulse,
        DamageInterval,
        true);
}

void ACityLifeIndiaHazardZone::HandleDamageEndOverlap(
    UPrimitiveComponent* OverlappedComponent,
    AActor* OtherActor,
    UPrimitiveComponent* OtherComp,
    int32 OtherBodyIndex)
{
    if (OtherActor == TargetPawn.Get())
    {
        TargetPawn.Reset();
        GetWorldTimerManager().ClearTimer(DamageTimer);
        bZeroHealthWarningShown = false;
    }
}

void ACityLifeIndiaHazardZone::ApplyDamagePulse()
{
    APawn* Pawn = TargetPawn.Get();
    if (!IsValid(Pawn))
    {
        GetWorldTimerManager().ClearTimer(DamageTimer);
        return;
    }

    AController* Controller = Pawn->GetController();
    ACityLifeIndiaPlayerState* PlayerState = Controller
        ? Cast<ACityLifeIndiaPlayerState>(Controller->PlayerState)
        : nullptr;
    if (!PlayerState)
    {
        return;
    }

    PlayerState->ApplyDamage(DamagePerPulse);
    if (PlayerState->GetHealth() <= 0 && !bZeroHealthWarningShown)
    {
        bZeroHealthWarningShown = true;
        if (GEngine)
        {
            GEngine->AddOnScreenDebugMessage(-1, 5.0f, FColor::Red, TEXT("Health depleted! Leave the hazard and visit a shop to recover."));
        }
    }
}
