class ShopDetails {

      ShopDetails({
    required this.uid,
    required this.shopmobilenumber,
    required this.shopname,
    required this.address,
    required this.area,
    required this.accountType,
    required this.email,
    required this.lat,
    required this.long,
    required this.category
  });




   String uid;
   String shopmobilenumber;
   String shopname;
   String address;
   String area;
   String accountType;
   String email;
   double lat;
   double long;
   String category;


   Map<String, String> toJson() {
    return {
      "uid":uid,
      "shopnumber":shopmobilenumber,
      "shopname":shopname,
      "address": address,
      "area": area,
      "accountType": accountType,
      "email": email,
      "lat": lat.toString(),
      "long": long.toString(),
      "category": category
    };
   }

  

}