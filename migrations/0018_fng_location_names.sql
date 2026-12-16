-- One name per AO: "AO (place)", matching FNG_LOCATIONS in functions/api/[[path]].js.
UPDATE fng_entries SET location = 'The Farm (Navin Elementary)' WHERE location IN ('The Farm', 'The Farm (Navin Elementary)', 'The Farm (Navin Elementary/Scott Farms)');
UPDATE fng_entries SET location = 'The Yard (Memorial Pavilion)' WHERE location IN ('The Yard', 'The Yard (Memorial Pavillion)', 'The Yard (Partners Park)');
UPDATE fng_entries SET location = 'The Factory (Memorial Stadium)' WHERE location IN ('The Factory', 'The Factory (Impact Stadium)', 'The  Factory (Impact Stadium)', 'The Factory (Memorial Stadium)');
UPDATE fng_entries SET location = 'The Plant (Eljer Park)' WHERE location IN ('The Plant', 'The Plant (Eljer Park)');
UPDATE fng_entries SET location = 'The Redzone (Ray Lewis Park)' WHERE location IN ('The Redzone', 'The Redzone (Ray Lewis Park)', 'The Red Zone (Ray Lewis Field)');
UPDATE fng_entries SET location = 'The Dock (Richwood Lake)' WHERE location IN ('The Dock', 'The Dock (Richwood Lake)');
UPDATE fng_entries SET location = 'The Cafeteria (Kroger)' WHERE location = 'The Cafeteria';
UPDATE fng_entries SET location = 'The Floor (Ace Parking Lot)' WHERE location IN ('The Floor', 'The Floor (Ace Parking Lot)');
UPDATE fng_entries SET location = 'The Forge (Richwood Park)' WHERE location = 'The Forge';
UPDATE fng_entries SET location = 'The Clocktower (Plain City Elementary)' WHERE location IN ('The Clocktower', 'The Clock Tower (Plain City Elementary)');
UPDATE fng_entries SET location = 'The Fountain (Bellefontaine Middle School)' WHERE location IN ('The Fountain', 'The Fountain (Bellefontaine Middle School)');
UPDATE fng_entries SET location = 'The Show (Richwood Fairgrounds)' WHERE location IN ('The Show', 'The Show (Richwood Fairgrounds)');
UPDATE fng_entries SET location = 'Evening Workout - Reservoir' WHERE location = 'Evening Workout - Resevoir';
