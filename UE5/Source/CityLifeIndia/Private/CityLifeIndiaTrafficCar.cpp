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

void ACityLifeIndiaTrafficCar::SetRoute(const TArray<FVector>& InRoute, const FLinearColor& PaintColor, float InSpeed)
{
    RoutePoints = InRoute;
    CurrentWaypoint = RoutePoints.Num() > 1 ? 1 : 0;
    CruiseSpeed = FMath::Max(100.0f, InSpeed);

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

    const FVector NewLocation = FMath::VInterpConstantTo(CurrentLocation, TargetLocation, DeltaSeconds, CruiseSpeed);
    SetActorLocation(NewLocation);
    const FRotator DesiredRotation(0.0f, Direction.Rotation().Yaw, 0.0f);
    SetActorRotation(FMath::RInterpTo(GetActorRotation(), DesiredRotation, DeltaSeconds, 3.5f));
}
