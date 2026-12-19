-- makes the created_at_date default as the current_date --
ALTER TABLE customers
ALTER COLUMN created_at_date SET DEFAULT CURRENT_DATE;

-- makes the created_at_date default as the current_date --
ALTER TABLE blacklist
ALTER COLUMN created_at_date SET DEFAULT CURRENT_DATE;

-- makes sure that email will not be null
ALTER TABLE customers
ALTER COLUMN email SET NOT NULL;


-- create function for deletion
create function delete_unused_address() returns trigger as $$
    begin
        delete from addresses a
        where a.id = old.fk_address_id
            and not exists(select 1 from customers where fk_address_id = a.id)
            and not exists(select 1 from locations where fk_address_id = a.id);
        return null;
    end;
    $$ language plpgsql;

-- create triggers to call
CREATE TRIGGER customer_address_cleanup
    after delete or update of fk_address_id
    on customers
    for each row
    execute function delete_unused_address();

CREATE TRIGGER location_address_cleanup
    after delete or update of fk_address_id
    on locations
    for each row
    execute function delete_unused_address();
