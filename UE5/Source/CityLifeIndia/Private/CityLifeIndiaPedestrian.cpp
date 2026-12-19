#include "CityLifeIndiaPedestrian.h"

#include "CityLifeIndiaTrafficSignal.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaPedestrian::ACityLifeIndiaPedestrian()
{
    PrimaryActorTick.bCanEverTick = true;
    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("PedestrianRoot"));
    SetRootComponent(SceneRoot);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigurePart = [this, &CubeFinder, &MaterialFinder](UStaticMeshComponent* Part, const TCHAR* Name, const FVector& Location, const FVector& Scale, const FLinearColor& Color)
    {
        Part->SetupAttachment(SceneRoot);
        if (CubeFinder.Succeeded()) { Part->SetStaticMesh(CubeFinder.Object); }
        Part->SetRelativeLocation(Location);
        Part->SetRelativeScale3D(Scale);
        Part->SetCollisionEnabled(ECollisionEnabled::NoCollision);
        if (MaterialFinder.Succeeded())
        {
            UMaterialInstanceDynamic* Material = UMaterialInstanceDynamic::Create(MaterialFinder.Object, this);
            if (Material)
            {
                Material->SetVectorParameterValue(TEXT("Color"), Color);
                Material->SetVectorParameterValue(TEXT("BaseColor"), Color);
                Part->SetMaterial(0, Material);
            }
        }
    };

    BodyVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PedestrianBody"));
    ConfigurePart(BodyVisual, TEXT("Body"), FVector(0.0f, 0.0f, 88.0f), FVector(0.28f, 0.22f, 0.48f), FLinearColor(0.12f, 0.30f, 0.58f));

    HeadVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PedestrianHead"));
    ConfigurePart(HeadVisual, TEXT("Head"), FVector(0.0f, 0.0f, 145.0f), FVector(0.16f, 0.16f, 0.16f), FLinearColor(0.62f, 0.40f, 0.27f));

    LeftLegVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PedestrianLeftLeg"));
    ConfigurePart(LeftLegVisual, TEXT("LeftLeg"), FVector(0.0f, -12.0f, 34.0f), FVector(0.09f, 0.10f, 0.34f), FLinearColor(0.12f, 0.13f, 0.16f));

    RightLegVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PedestrianRightLeg"));
    ConfigurePart(RightLegVisual, TEXT("RightLeg"), FVector(0.0f, 12.0f, 34.0f), FVector(0.09f, 0.10f, 0.34f), FLinearColor(0.12f, 0.13f, 0.16f));
}

void ACityLifeIndiaPedestrian::SetRoute(const TArray<FVector>& InRoute, const FLinearColor& ClothingColor, float InWalkSpeed)
{
    RoutePoints = InRoute;
    CurrentWaypoint = RoutePoints.Num() > 1 ? 1 : 0;
    WalkSpeed = FMath::Max(40.0f, InWalkSpeed);
    bUseSignalControlledCrossing = false;
    bPingPongCrossing = false;
    CrossingSignal.Reset();

    if (RoutePoints.Num() > 0)
    {
        SetActorLocation(RoutePoints[0]);
    }

    if (BodyVisual)
    {
        if (UMaterialInstanceDynamic* Material = Cast<UMaterialInstanceDynamic>(BodyVisual->GetMaterial(0)))
        {
            Material->SetVectorParameterValue(TEXT("Color"), ClothingColor);
            Material->SetVectorParameterValue(TEXT("BaseColor"), ClothingColor);
        }
    }
}

void ACityLifeIndiaPedestrian::SetCrosswalkRoute(
    const TArray<FVector>& InRoute,
    const FLinearColor& ClothingColor,
    float InWalkSpeed,
    ACityLifeIndiaTrafficSignal* InSignal,
    bool bInCrossesEastWestRoad)
{
    SetRoute(InRoute, ClothingColor, InWalkSpeed);
    bUseSignalControlledCrossing = true;
    bPingPongCrossing = true;
    bCrossesEastWestRoad = bInCrossesEastWestRoad;
    CrossingSignal = InSignal;
}

void ACityLifeIndiaPedestrian::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (RoutePoints.Num() < 2 || !RoutePoints.IsValidIndex(CurrentWaypoint))
    {
        return;
    }

    // Fail safe: a crosswalk walker must have a signal and a full green crossing phase.
    if (bUseSignalControlledCrossing)
    {
        if (!CrossingSignal.IsValid())
        {
            return;
        }

        const bool bCanCross = bCrossesEastWestRoad
            ? CrossingSignal->CanPedestriansCrossEastWestRoad()
            : CrossingSignal->CanPedestriansCrossNorthSouthRoad();

        if (!bCanCross)
        {
            LeftLegVisual->SetRelativeRotation(FRotator::ZeroRotator);
            RightLegVisual->SetRelativeRotation(FRotator::ZeroRotator);
            return;
        }
    }

    const FVector CurrentLocation = GetActorLocation();
    const FVector TargetLocation = RoutePoints[CurrentWaypoint];
    const FVector ToTarget = TargetLocation - CurrentLocation;
    const float Distance = ToTarget.Size2D();

    if (Distance < 70.0f)
    {
        if (bPingPongCrossing)
        {
            CurrentWaypoint = CurrentWaypoint == 0 ? 1 : 0;
        }
        else
        {
            CurrentWaypoint = (CurrentWaypoint + 1) % RoutePoints.Num();
        }
        return;
    }

    const FVector Direction = ToTarget.GetSafeNormal2D();
    const float TravelDistance = FMath::Min(Distance, WalkSpeed * DeltaSeconds);
    SetActorLocation(CurrentLocation + Direction * TravelDistance);
    SetActorRotation(FRotator(0.0f, Direction.Rotation().Yaw, 0.0f));

    WalkCycleTime += DeltaSeconds * 8.0f;
    const float LegSwing = FMath::Sin(WalkCycleTime) * 22.0f;
    LeftLegVisual->SetRelativeRotation(FRotator(LegSwing, 0.0f, 0.0f));
    RightLegVisual->SetRelativeRotation(FRotator(-LegSwing, 0.0f, 0.0f));
    BodyVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 88.0f + FMath::Abs(FMath::Sin(WalkCycleTime * 2.0f)) * 3.0f));
}
