class Rescue {
  constructor({
    id,
    name,
    arrival_date,
    sex,
    sterile,
    img,
    price,
    weight,
    color,
    birthday_date,
    tame,
    child_friendly,
    other_animals,
    fk_dependant_on_other_rescue_id,
    fk_race_id,
    fk_location_id,
    fk_status_id,
    notes,
  }) {
    this.id = id;
    this.name = name;
    this.arrival_date = arrival_date;
    this.sex = sex;
    this.sterile = sterile;
    this.img = img;
    this.price = price;
    this.weight = weight;
    this.color = color;
    this.birthday_date = birthday_date;
    this.tame = tame;
    this.child_friendly = child_friendly;
    this.other_animals = other_animals;
    this.fk_dependant_on_other_rescue_id = fk_dependant_on_other_rescue_id;
    this.fk_race_id = fk_race_id;
    this.fk_location_id = fk_location_id;
    this.fk_status_id = fk_status_id;
    this.notes = notes;
  }
}

export default Rescue;
