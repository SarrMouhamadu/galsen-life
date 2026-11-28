#include "World/DakarCityGeoJsonActor.h"
#include "Components/SplineComponent.h"
#include "Dom/JsonObject.h"
#include "Misc/FileHelper.h"
#include "Misc/Paths.h"
#include "Serialization/JsonReader.h"
#include "Serialization/JsonSerializer.h"

ADakarCityGeoJsonActor::ADakarCityGeoJsonActor()
{
	PrimaryActorTick.bCanEverTick = false;
	RootComponent = CreateDefaultSubobject<USceneComponent>(TEXT("Root"));
}

FVector ADakarCityGeoJsonActor::LatLonToUnrealCm(double Lat, double Lon) const
{
	constexpr double MetersPerDegLat = 111320.0;
	const double MetersPerDegLon = 111320.0 * FMath::Cos(FMath::DegreesToRadians(OriginLatitude));
	const double Xm = (Lon - OriginLongitude) * MetersPerDegLon;
	const double Ym = -(Lat - OriginLatitude) * MetersPerDegLat; // Nord = -Y en repère UE standard
	return FVector(static_cast<float>(Xm * 100.0), static_cast<float>(Ym * 100.0), 0.0f);
}

void ADakarCityGeoJsonActor::BuildRoadsFromGeoJson()
{
	const FString FullPath = FPaths::Combine(FPaths::ProjectContentDir(), RelativeGeoJsonPath);
	FString JsonRaw;
	if (!FFileHelper::LoadFileToString(JsonRaw, *FullPath))
	{
		UE_LOG(LogTemp, Error, TEXT("[DakarGIS] GeoJSON introuvable : %s"), *FullPath);
		return;
	}

	TSharedPtr<FJsonObject> RootObj;
	const TSharedRef<TJsonReader<>> Reader = TJsonReaderFactory<>::Create(JsonRaw);
	if (!FJsonSerializer::Deserialize(Reader, RootObj) || !RootObj.IsValid())
	{
		UE_LOG(LogTemp, Error, TEXT("[DakarGIS] Echec parsing JSON : %s"), *FullPath);
		return;
	}

	const TArray<TSharedPtr<FJsonValue>>* Features = nullptr;
	if (!RootObj->TryGetArrayField(TEXT("features"), Features))
	{
		return;
	}

	LoadedRoadSplines = 0;
	for (const TSharedPtr<FJsonValue>& FeatVal : *Features)
	{
		const TSharedPtr<FJsonObject>* FeatObj = nullptr;
		if (!FeatVal->TryGetObject(FeatObj)) { continue; }

		const TSharedPtr<FJsonObject>* GeomObj = nullptr;
		if (!(*FeatObj)->TryGetObjectField(TEXT("geometry"), GeomObj)) { continue; }

		FString GeomType;
		if (!(*GeomObj)->TryGetStringField(TEXT("type"), GeomType) || GeomType != TEXT("LineString"))
		{
			continue;
		}

		const TArray<TSharedPtr<FJsonValue>>* Coords = nullptr;
		if (!(*GeomObj)->TryGetArrayField(TEXT("coordinates"), Coords) || Coords->Num() < 2)
		{
			continue;
		}

		USplineComponent* Spline = NewObject<USplineComponent>(this);
		Spline->SetupAttachment(RootComponent);
		Spline->ClearSplinePoints(false);
		Spline->ComponentTags.Add(TEXT("DakarRoad"));

		for (const TSharedPtr<FJsonValue>& PtVal : *Coords)
		{
			const TArray<TSharedPtr<FJsonValue>>* LonLat = nullptr;
			if (PtVal->TryGetArray(LonLat) && LonLat->Num() >= 2)
			{
				const double Lon = (*LonLat)[0]->AsNumber();
				const double Lat = (*LonLat)[1]->AsNumber();
				Spline->AddSplinePoint(LatLonToUnrealCm(Lat, Lon), ESplineCoordinateSpace::Local, false);
			}
		}
		Spline->UpdateSpline();
		Spline->RegisterComponent();
		LoadedRoadSplines++;
	}

	UE_LOG(LogTemp, Log, TEXT("[DakarGIS] %d splines routieres de Dakar generees depuis %s"), LoadedRoadSplines, *FullPath);
}
