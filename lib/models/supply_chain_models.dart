// The main object that moves through the supply chain
class CropBatch {
  final String batchId; // Unique Blockchain ID
  HarvestData? harvest;
  LogisticsData? logistics;
  WholesalerData? wholesaler;
  RetailerData? retailer;

  CropBatch({required this.batchId, this.harvest, this.logistics, this.wholesaler, this.retailer});
}

class HarvestData {
  String farmerName;
  String farmerGroup;
  String cropName;
  DateTime dateOfHarvest;
  String variety;
  String breed; // e.g., for specific organic strains
  int quantity; 
  double totalKgs;
  String batchNumber;
  String qualityStatus;
  String packagingDetail;

  HarvestData({
    required this.farmerName, required this.farmerGroup, required this.cropName,
    required this.dateOfHarvest, required this.variety, required this.breed,
    required this.quantity, required this.totalKgs, required this.batchNumber,
    required this.qualityStatus, required this.packagingDetail,
  });
}

class LogisticsData {
  String modeOfTransport;
  String loadingDetail;
  String packingDetail;
  DateTime timestamp;
  String loadedFrom;
  String despatchDestination;
  String deliveredTo;
  String timeTaken;
  String storageInTransport; // e.g., "Cold Storage 4°C"

  LogisticsData({
    required this.modeOfTransport, required this.loadingDetail, required this.packingDetail,
    required this.timestamp, required this.loadedFrom, required this.despatchDestination,
    required this.deliveredTo, required this.timeTaken, required this.storageInTransport,
  });
}

class WholesalerData {
  String deliveredTo;
  double quantityReceived;
  int packages;
  DateTime timestamp;

  WholesalerData({
    required this.deliveredTo, required this.quantityReceived, 
    required this.packages, required this.timestamp,
  });
}

class RetailerData {
  double totalQuantity;
  double buyPrice;
  double sellingPrice;
  double availableQuantity;
  String quality;

  RetailerData({
    required this.totalQuantity, required this.buyPrice, 
    required this.sellingPrice, required this.availableQuantity, required this.quality,
  });
}