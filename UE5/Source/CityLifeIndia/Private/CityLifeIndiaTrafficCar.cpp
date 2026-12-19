#include "CityLifeIndiaTrafficCar.h"

#include "CityLifeIndiaTrafficSignal.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "EngineUtils.h"
#include "Materials/MaterialInterface.h"
#include "Materials/MaterialInstanceDynamic.h"
#include "UObject/ConstructorHelpers.h"

ACityLifeIndiaTrafficCar::ACityLifeIndiaTrafficCar()
{
    PrimaryActorTick.bCanEverTick = true;
    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("TrafficCarRoot"));
    SetRootComponent(SceneRoot);

    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CylinderFinder(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
    static ConstructorHelpers::FObjectFinder<UMaterialInterface> MaterialFinder(TEXT("/Engine/BasicShapes/BasicShapeMaterial"));

    auto ConfigurePart = [this, &CubeFinder, &CylinderFinder, &MaterialFinder](UStaticMeshComponent* Part, const FVector& Location, const FVector& Scale, const FRotator& Rotation, const FLinearColor& Color, bool bUseWheelMesh)
    {
        Part->SetupAttachment(SceneRoot);
        if (bUseWheelMesh)
        {
            if (CylinderFinder.Succeeded()) { Part->SetStaticMesh(CylinderFinder.Object); }
        }
        else if (CubeFinder.Succeeded())
        {
            Part->SetStaticMesh(CubeFinder.Object);
        }
        Part->SetRelativeLocation(Location);
        Part->SetRelativeScale3D(Scale);
        Part->SetRelativeRotation(Rotation);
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

    BodyVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficCarBody"));
    ConfigurePart(BodyVisual, FVector(0.0f, 0.0f, 48.0f), FVector(1.65f, 0.78f, 0.34f), FRotator::ZeroRotator, FLinearColor(0.78f, 0.58f, 0.08f), false);

    CabinVisual = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficCarCabin"));
    ConfigurePart(CabinVisual, FVector(-18.0f, 0.0f, 82.0f), FVector(0.78f, 0.68f, 0.38f), FRotator::ZeroRotator, FLinearColor(0.10f, 0.22f, 0.28f), false);

    const FLinearColor WheelColor(0.025f, 0.028f, 0.032f);
    const FRotator WheelRotation(90.0f, 0.0f, 0.0f);
    WheelFrontLeft = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficWheelFrontLeft"));
    ConfigurePart(WheelFrontLeft, FVector(105.0f, -72.0f, 20.0f), FVector(0.23f, 0.12f, 0.23f), WheelRotation, WheelColor, true);
    WheelFrontRight = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficWheelFrontRight"));
    ConfigurePart(WheelFrontRight, FVector(105.0f, 72.0f, 20.0f), FVector(0.23f, 0.12f, 0.23f), WheelRotation, WheelColor, true);
    WheelRearLeft = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficWheelRearLeft"));
    ConfigurePart(WheelRearLeft, FVector(-105.0f, -72.0f, 20.0f), FVector(0.23f, 0.12f, 0.23f), WheelRotation, WheelColor, true);
    WheelRearRight = CreateDefaultSubobject<UStaticMeshComponent>(TEXT("TrafficWheelRearRight"));
    ConfigurePart(WheelRearRight, FVector(-105.0f, 72.0f, 20.0f), FVector(0.23f, 0.12f, 0.23f), WheelRotation, WheelColor, true);
}

void ACityLifeIndiaTrafficCar::BeginPlay()
{
    Super::BeginPlay();

    if (GetWorld())
    {
        for (TActorIterator<ACityLifeIndiaTrafficSignal> It(GetWorld()); It; ++It)
        {
            TrafficSignal = *It;
            break;
        }
    }
}

void ACityLifeIndiaTrafficCar::SetRoute(const TArray<FVector>& InRoute, const FLinearColor& PaintColor, float InSpeed, ECityLifeTrafficVehicleStyle VehicleStyle)
{
    RoutePoints = InRoute;
    CurrentWaypoint = RoutePoints.Num() > 1 ? 1 : 0;
    CruiseSpeed = FMath::Max(100.0f, InSpeed);

    // Give the same lightweight shell distinct local road-vehicle silhouettes.
    switch (VehicleStyle)
    {
    case ECityLifeTrafficVehicleStyle::AutoRickshaw:
        BodyVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 43.0f));
        BodyVisual->SetRelativeScale3D(FVector(1.02f, 0.70f, 0.32f));
        CabinVisual->SetRelativeLocation(FVector(-30.0f, 0.0f, 88.0f));
        CabinVisual->SetRelativeScale3D(FVector(0.58f, 0.62f, 0.48f));
        WheelFrontLeft->SetRelativeLocation(FVector(100.0f, 0.0f, 18.0f));
        WheelFrontLeft->SetRelativeScale3D(FVector(0.19f, 0.11f, 0.19f));
        WheelFrontRight->SetVisibility(false);
        WheelRearLeft->SetRelativeLocation(FVector(-85.0f, -58.0f, 16.0f));
        WheelRearRight->SetRelativeLocation(FVector(-85.0f, 58.0f, 16.0f));
        break;

    case ECityLifeTrafficVehicleStyle::CityBus:
        BodyVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 62.0f));
        BodyVisual->SetRelativeScale3D(FVector(2.55f, 0.92f, 0.50f));
        CabinVisual->SetRelativeLocation(FVector(-12.0f, 0.0f, 126.0f));
        CabinVisual->SetRelativeScale3D(FVector(2.08f, 0.84f, 0.40f));
        WheelFrontLeft->SetRelativeLocation(FVector(178.0f, -84.0f, 22.0f));
        WheelFrontRight->SetRelativeLocation(FVector(178.0f, 84.0f, 22.0f));
        WheelRearLeft->SetRelativeLocation(FVector(-178.0f, -84.0f, 22.0f));
        WheelRearRight->SetRelativeLocation(FVector(-178.0f, 84.0f, 22.0f));
        WheelFrontLeft->SetRelativeScale3D(FVector(0.29f, 0.13f, 0.29f));
        WheelFrontRight->SetRelativeScale3D(FVector(0.29f, 0.13f, 0.29f));
        WheelRearLeft->SetRelativeScale3D(FVector(0.29f, 0.13f, 0.29f));
        WheelRearRight->SetRelativeScale3D(FVector(0.29f, 0.13f, 0.29f));
        WheelFrontRight->SetVisibility(true);
        break;

    case ECityLifeTrafficVehicleStyle::Car:
    default:
        BodyVisual->SetRelativeLocation(FVector(0.0f, 0.0f, 48.0f));
        BodyVisual->SetRelativeScale3D(FVector(1.65f, 0.78f, 0.34f));
        CabinVisual->SetRelativeLocation(FVector(-18.0f, 0.0f, 82.0f));
        CabinVisual->SetRelativeScale3D(FVector(0.78f, 0.68f, 0.38f));
        WheelFrontLeft->SetRelativeLocation(FVector(105.0f, -72.0f, 20.0f));
        WheelFrontRight->SetRelativeLocation(FVector(105.0f, 72.0f, 20.0f));
        WheelRearLeft->SetRelativeLocation(FVector(-105.0f, -72.0f, 20.0f));
        WheelRearRight->SetRelativeLocation(FVector(-105.0f, 72.0f, 20.0f));
        WheelFrontLeft->SetRelativeScale3D(FVector(0.23f, 0.12f, 0.23f));
        WheelFrontRight->SetRelativeScale3D(FVector(0.23f, 0.12f, 0.23f));
        WheelRearLeft->SetRelativeScale3D(FVector(0.23f, 0.12f, 0.23f));
        WheelRearRight->SetRelativeScale3D(FVector(0.23f, 0.12f, 0.23f));
        WheelFrontRight->SetVisibility(true);
        break;
    }

    if (RoutePoints.Num() > 0)
    {
        SetActorLocation(RoutePoints[0]);
    }

    if (BodyVisual)
    {
        if (UMaterialInstanceDynamic* Material = Cast<UMaterialInstanceDynamic>(BodyVisual->GetMaterial(0)))
        {
            Material->SetVectorParameterValue(TEXT("Color"), PaintColor);
            Material->SetVectorParameterValue(TEXT("BaseColor"), PaintColor);
        }
    }
}

void ACityLifeIndiaTrafficCar::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);

    if (RoutePoints.Num() < 2 || !RoutePoints.IsValidIndex(CurrentWaypoint))
    {
        return;
    }

    const FVector CurrentLocation = GetActorLocation();
    const FVector TargetLocation = RoutePoints[CurrentWaypoint];
    const FVector ToTarget = TargetLocation - CurrentLocation;
    const float Distance = ToTarget.Size2D();

    if (Distance < 120.0f)
    {
        CurrentWaypoint = (CurrentWaypoint + 1) % RoutePoints.Num();
        return;
    }

    const FVector Direction = ToTarget.GetSafeNormal2D();

    // Hold at the junction approach until the matching traffic phase is green.
    if (TrafficSignal.IsValid())
    {
        const bool bEastWestLane = FMath::Abs(Direction.X) >= FMath::Abs(Direction.Y);
        if (bEastWestLane && FMath::Abs(CurrentLocation.Y) < 360.0f)
        {
            if (Direction.X > 0.5f && CurrentLocation.X >= -1100.0f && CurrentLocation.X <= -520.0f && !TrafficSignal->IsEastWestGreen())
            {
                return;
            }
            if (Direction.X < -0.5f && CurrentLocation.X <= 1100.0f && CurrentLocation.X >= 520.0f && !TrafficSignal->IsEastWestGreen())
            {
                return;
            }
        }
        else if (!bEastWestLane && FMath::Abs(CurrentLocation.X) < 360.0f)
        {
            if (Direction.Y > 0.5f && CurrentLocation.Y >= -1100.0f && CurrentLocation.Y <= -520.0f && !TrafficSignal->IsNorthSouthGreen())
            {
                return;
            }
            if (Direction.Y < -0.5f && CurrentLocation.Y <= 1100.0f && CurrentLocation.Y >= 520.0f && !TrafficSignal->IsNorthSouthGreen())
            {
                return;
            }
        }
    }

    // Basic same-lane headway: ease off behind a slower or signal-stopped traffic vehicle.
    float SafeFollowingSpeed = CruiseSpeed;
    if (GetWorld())
    {
        for (TActorIterator<ACityLifeIndiaTrafficCar> It(GetWorld()); It; ++It)
        {
            const ACityLifeIndiaTrafficCar* OtherVehicle = *It;
            if (!IsValid(OtherVehicle) || OtherVehicle == this)
            {
                continue;
            }

            const FVector ToOther = OtherVehicle->GetActorLocation() - CurrentLocation;
            const float AheadDistance = FVector::DotProduct(Direction, ToOther);
            const float LateralDistance = FMath::Abs(Direction.X * ToOther.Y - Direction.Y * ToOther.X);

            if (AheadDistance > 0.0f && AheadDistance < 460.0f && LateralDistance < 105.0f)
            {
                const float HeadwayFactor = FMath::Clamp((AheadDistance - 190.0f) / 270.0f, 0.0f, 1.0f);
                SafeFollowingSpeed = FMath::Min(SafeFollowingSpeed, CruiseSpeed * HeadwayFactor);
            }
        }
    }

    const FVector NewLocation = FMath::VInterpConstantTo(CurrentLocation, TargetLocation, DeltaSeconds, SafeFollowingSpeed);
    SetActorLocation(NewLocation);
    const FRotator DesiredRotation(0.0f, Direction.Rotation().Yaw, 0.0f);
    SetActorRotation(FMath::RInterpTo(GetActorRotation(), DesiredRotation, DeltaSeconds, 3.5f));
}
