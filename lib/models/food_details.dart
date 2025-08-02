class FoodDetails {

            FoodDetails({
    required this.shopname,
    required this.shopaddress,
    required this.shopnumber,
    required this.dateofproduce,
    required this.itemDescription,
    required this.area,
    required this.imageFileURL,
    required this.quantity,
    required this.userid,
    required this.shopprice,
    required this.commision,
    required this.lat,
    required this.long,
    required this.category

  });






   String shopname;
   String shopaddress;
   String shopnumber;
   String dateofproduce;
   String itemDescription;
   String area;
   String imageFileURL;
   int quantity;
   String userid;
   int shopprice;
   int commision;
   String lat;
   String long;
   String category;



   Map<String, dynamic> toJson() {
    return {
      "shopname":shopname,
      "shopaddress":shopaddress,
      "shopmobile":shopnumber,
      "dateofproduce": dateofproduce,
      "itemDescription":itemDescription,
      "imageFileURL": imageFileURL,
      "quantity": quantity,
      "userid": userid,
      "shopprice":shopprice,
      "commision":commision,
      "lat":lat,
      "long":long,
      "category":category

      
    };
   }

  

}