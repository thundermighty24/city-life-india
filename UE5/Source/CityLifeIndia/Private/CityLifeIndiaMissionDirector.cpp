#include "CityLifeIndiaMissionDirector.h"

#include "CityLifeIndiaPlayerState.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/Engine.h"
#include "Engine/StaticMesh.h"
#include "GameFramework/Pawn.h"
#include "GameFramework/PlayerController.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaMissionDirector::ACityLifeIndiaMissionDirector()
{
    PrimaryActorTick.bCanEverTick = true;
    USceneComponent* SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("MissionRoot"));
    SetRootComponent(SceneRoot);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CylinderFinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigureMarker = [this, &CylinderFinder, &MaterialFinder](UStaticMeshComponent* Marker, const FVector& Location, const FLinearColor& Color)
    {
        Marker->SetupAttachment(RootComponent);
        if (CylinderFinder.Succeeded()) { Marker->SetStaticMesh(CylinderFinder.Object); }
        Marker->SetRelativeLocation(Location);
        Marker->SetRelativeScale3D(FVector(0.48f, 0.48f, 1.65f));
        Marker->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        Marker->SetCastShadow(true);

        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (Material)
            {
                Material->SetVectorParameterValue(TEXT("Color"), Color);
                Material->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Marker->SetMaterial(0, Material);
            }
        }
    };

    PickupMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("ParcelPickupMarker"));
    ConfigureMarker(PickupMarker, PickupLocation, FLinearColor(0.95f, 0.58f, 0.08f));

    HarbourMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("HarbourDeliveryMarker"));
    ConfigureMarker(HarbourMarker, HarbourLocation, FLinearColor(0.08f, 0.68f, 0.88f));

    MarketPickupMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("MarketPickupMarker"));
    ConfigureMarker(MarketPickupMarker, MarketPickupLocation, FLinearColor(0.92f, 0.42f, 0.08f));

    MarketDeliveryMarker = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("MarketDeliveryMarker"));
    ConfigureMarker(MarketDeliveryMarker, MarketDeliveryLocation, FLinearColor(0.18f, 0.78f, 0.42f));

    HarbourMarker->SetVisibility(false, true);
    MarketPickupMarker->SetVisibility(false, true);
    MarketDeliveryMarker->SetVisibility(false, true);
}

void ACityLifeIndiaMissionDirector::SetStage(EDeliveryStage NewStage, ACityLifeIndiaPlayerState* CityPlayerState)
{
    DeliveryStage = NewStage;

    PickupMarker->SetVisibility(NewStage == EDeliveryStage::WaitingForHarbourPickup, true);
    HarbourMarker->SetVisibility(NewStage == EDeliveryStage::DeliveringToHarbour, true);
    MarketPickupMarker->SetVisibility(NewStage == EDeliveryStage::WaitingForMarketPickup, true);
    MarketDeliveryMarker->SetVisibility(NewStage == EDeliveryStage::DeliveringToMarket, true);

    if (!CityPlayerState)
    {
        return;
    }

    switch (NewStage)
    {
    case EDeliveryStage::WaitingForHarbourPickup:
        CityPlayerState->SetMissionObjective(TEXT("Mission 1: Find the parcel near the bus stop."));
        break;
    case EDeliveryStage::DeliveringToHarbour:
        CityPlayerState->SetMissionObjective(TEXT("Mission 1: Deliver the parcel to the Old Pier."));
        break;
    case EDeliveryStage::WaitingForMarketPickup:
        CityPlayerState->SetMissionObjective(TEXT("Mission 2: Collect the supply box at the fish market."));
        break;
    case EDeliveryStage::DeliveringToMarket:
        CityPlayerState->SetMissionObjective(TEXT("Mission 2: Deliver the supplies to the tea shop."));
        break;
    case EDeliveryStage::Completed:
        CityPlayerState->SetMissionObjective(TEXT("Starter missions complete. Explore the coastal town."));
        break;
    }
}

void ACityLifeIndiaMissionDirector::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    ElapsedTime += DeltaSeconds;

    const auto AnimateMarker = [this, DeltaSeconds](UStaticMeshComponent* Marker, const FVector& BaseLocation)
    {
        if (Marker && Marker->IsVisible())
        {
            FVector Location = BaseLocation;
            Location.Z += FMath::Sin(ElapsedTime * 2.0f) * 18.0f;
            Marker->SetRelativeLocation(Location);
            Marker->AddLocalRotation(FRotator(0.0f, 65.0f * DeltaSeconds, 0.0f));
        }
    };

    AnimateMarker(PickupMarker, PickupLocation);
    AnimateMarker(HarbourMarker, HarbourLocation);
    AnimateMarker(MarketPickupMarker, MarketPickupLocation);
    AnimateMarker(MarketDeliveryMarker, MarketDeliveryLocation);

    APlayerController* PlayerController = GetWorld() ? GetWorld()->GetFirstPlayerController() : nullptr;
    APawn* PlayerPawn = PlayerController ? PlayerController->GetPawn() : nullptr;
    ACityLifeIndiaPlayerState* CityPlayerState = PlayerController ? Cast<ACityLifeIndiaPlayerState>(PlayerController->PlayerState) : nullptr;

    if (!CityPlayerState)
    {
        return;
    }

    if (!bInitializedPlayerObjective)
    {
        if (CityPlayerState->HasCompletedMarketMission())
        {
            SetStage(EDeliveryStage::Completed, CityPlayerState);
        }
        else if (CityPlayerState->HasCompletedHarbourMission())
        {
            SetStage(EDeliveryStage::WaitingForMarketPickup, CityPlayerState);
        }
        else
        {
            SetStage(EDeliveryStage::WaitingForHarbourPickup, CityPlayerState);
        }
        bInitializedPlayerObjective = true;
    }

    // Reconcile a manual save-slot load with the in-world mission markers.
    if (CityPlayerState->HasCompletedMarketMission() && DeliveryStage != EDeliveryStage::Completed)
    {
        SetStage(EDeliveryStage::Completed, CityPlayerState);
    }
    else if (CityPlayerState->HasCompletedHarbourMission() &&
        (DeliveryStage == EDeliveryStage::WaitingForHarbourPickup || DeliveryStage == EDeliveryStage::DeliveringToHarbour))
    {
        SetStage(EDeliveryStage::WaitingForMarketPickup, CityPlayerState);
    }
    else if (!CityPlayerState->HasCompletedHarbourMission() &&
        (DeliveryStage == EDeliveryStage::WaitingForMarketPickup || DeliveryStage == EDeliveryStage::DeliveringToMarket || DeliveryStage == EDeliveryStage::Completed))
    {
        SetStage(EDeliveryStage::WaitingForHarbourPickup, CityPlayerState);
    }

    if (!PlayerPawn)
    {
        return;
    }

    const FVector PlayerLocation = PlayerPawn->GetActorLocation();

    switch (DeliveryStage)
    {
    case EDeliveryStage::WaitingForHarbourPickup:
        if (FVector::Dist2D(PlayerLocation, PickupLocation) <= 260.0f)
        {
            SetStage(EDeliveryStage::DeliveringToHarbour, CityPlayerState);
            if (GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 6.0f, FColor::Yellow, TEXT("MISSION 1 STARTED: Deliver the parcel to the Old Pier."));
            }
        }
        break;

    case EDeliveryStage::DeliveringToHarbour:
        if (FVector::Dist2D(PlayerLocation, HarbourLocation) <= 300.0f)
        {
            CityPlayerState->CompleteHarbourMission(500);
            SetStage(EDeliveryStage::WaitingForMarketPickup, CityPlayerState);
            if (GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 7.0f, FColor::Green, TEXT("MISSION 1 COMPLETE: Rs. 500 added. New supply delivery unlocked!"));
            }
        }
        break;

    case EDeliveryStage::WaitingForMarketPickup:
        if (FVector::Dist2D(PlayerLocation, MarketPickupLocation) <= 260.0f)
        {
            SetStage(EDeliveryStage::DeliveringToMarket, CityPlayerState);
            if (GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 6.0f, FColor::Yellow, TEXT("MISSION 2 STARTED: Take the supplies to the tea shop."));
            }
        }
        break;

    case EDeliveryStage::DeliveringToMarket:
        if (FVector::Dist2D(PlayerLocation, MarketDeliveryLocation) <= 260.0f)
        {
            CityPlayerState->CompleteMarketMission(750);
            SetStage(EDeliveryStage::Completed, CityPlayerState);
            if (GEngine)
            {
                GEngine->AddOnScreenDebugMessage(-1, 8.0f, FColor::Green, TEXT("MISSION 2 COMPLETE: Rs. 750 added. Starter missions complete!"));
            }
        }
        break;

    case EDeliveryStage::Completed:
        break;
    }
}
