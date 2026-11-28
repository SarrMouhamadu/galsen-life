#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "DakarCityGeoJsonActor.generated.h"

class USplineComponent;

/**
 * Charge le fichier OSM GeoJSON réel de Dakar (Content/Data/dakar_plateau.geojson)
 * et génère automatiquement les splines routières en coordonnées UE5 (cm),
 * prêtes à être consommées par UE5 PCG (Procedural Content Generation).
 */
UCLASS()
class GALSENLIFE_API ADakarCityGeoJsonActor : public AActor
{
	GENERATED_BODY()

public:
	ADakarCityGeoJsonActor();

	/** Chemin relatif dans Content/ vers le GeoJSON de Dakar */
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|GIS")
	FString RelativeGeoJsonPath = TEXT("Data/dakar_plateau.geojson");

	/** Origine géographique (Dakar Plateau / Place de l'Indépendance) */
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|GIS")
	double OriginLatitude = 14.6708;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Dakar|GIS")
	double OriginLongitude = -17.4381;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Dakar|GIS")
	int32 LoadedRoadSplines = 0;

	UFUNCTION(BlueprintCallable, CallInEditor, Category = "Dakar|GIS")
	void BuildRoadsFromGeoJson();

protected:
	FVector LatLonToUnrealCm(double Lat, double Lon) const;
};
