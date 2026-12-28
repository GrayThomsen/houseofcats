import {strict as assert} from "node:assert";
import {test} from "node:test";
import {updateCustomerSchema} from "./updateCustomer.dto.js";

test("accepts partial customer and address updates", () => {
  assert.deepEqual(updateCustomerSchema.parse({first_name: " Ada "}), {
    first_name: "Ada",
  });
  assert.deepEqual(updateCustomerSchema.parse({address: {floor: null}}), {
    address: {floor: null},
  });
});

test("rejects empty updates and unknown fields", () => {
  for (const body of [{}, {address: {}}, {unknown: "value"}, {address: {unknown: "value"}}]) {
    assert.equal(updateCustomerSchema.safeParse(body).success, false);
  }
});

test("rejects invalid values in partial updates", () => {
  assert.equal(updateCustomerSchema.safeParse({email: "invalid"}).success, false);
  assert.equal(updateCustomerSchema.safeParse({birthday_date: null}).success, false);
  assert.equal(updateCustomerSchema.safeParse({address: {city: null}}).success, false);
});
