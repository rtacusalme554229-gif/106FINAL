const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

const {
  doc,
  setDoc,
  getDoc,
  updateDoc,
  writeBatch,
  Timestamp,
  serverTimestamp,
} = require('firebase/firestore');

const fs = require('node:fs');
const assert = require('node:assert/strict');
const { test, before, after, beforeEach } = require('node:test');

let env;
let customer;
let customer2;
let owner;

const shopId = 'owner1';
const barberId = 'barber1';
const serviceId = 'service1';

const shopPath = `barbershops/${shopId}`;

// Use a future date in Philippine time.
const tomorrow = new Date(
  Date.now() + 8 * 3600000 + 86400000
);

const year = tomorrow.getUTCFullYear();
const month = tomorrow.getUTCMonth();
const day = tomorrow.getUTCDate();

const pad = (n) => String(n).padStart(2, '0');

const dateKey =
  `${year}${pad(month + 1)}${pad(day)}`;

const dayPath =
  `${shopPath}/bookingDays/${barberId}_${dateKey}`;

function appointmentTime(hour, minute) {
  return Timestamp.fromMillis(
    Date.UTC(
      year,
      month,
      day,
      hour - 8,
      minute
    )
  );
}

function appointmentData(
  customerId,
  hour = 10,
  minute = 0,
  duration = 30
) {
  const start = appointmentTime(hour, minute);
  const slots = [];

  for (
    let offset = 0;
    offset < duration;
    offset += 15
  ) {
    const total = hour * 60 + minute + offset;

    slots.push(
      pad(Math.floor(total / 60)) +
      pad(total % 60)
    );
  }

  return {
    customerId,
    shopId,
    shopName: 'Trimly Test Shop',
    serviceId,
    serviceName: 'Haircut',
    barberId,
    barberName: 'Test Barber',
    appointmentDateTime: start,
    durationMinutes: duration,
    endDateTime: Timestamp.fromMillis(
      start.toMillis() + duration * 60000
    ),
    reservedSlotIds: slots,
    price: 150,
    status: 'pending',
    createdAt: serverTimestamp(),
  };
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-trimly',
    firestore: {
      host: '127.0.0.1',
      port: 8080,
      rules: fs.readFileSync(
        'firestore.rules',
        'utf8'
      ),
    },
  });

  customer = env
    .authenticatedContext('customer1')
    .firestore();

  customer2 = env
    .authenticatedContext('customer2')
    .firestore();

  owner = env
    .authenticatedContext('owner1')
    .firestore();
});

beforeEach(async () => {
  await env.clearFirestore();

  await env.withSecurityRulesDisabled(
    async (context) => {
      const db = context.firestore();

      for (const uid of [
        'customer1',
        'customer2',
        'owner1',
      ]) {
        await setDoc(doc(db, 'users', uid), {
          uid,
          fullName: uid,
          email: `${uid}@test.com`,
          role: uid === 'owner1'
            ? 'owner'
            : 'customer',
          approvalStatus: uid === 'owner1'
            ? 'approved'
            : 'not_required',
          createdAt: serverTimestamp(),
        });
      }

      await setDoc(doc(db, shopPath), {
        ownerId: shopId,
        shopName: 'Trimly Test Shop',
        location: 'Davao City',
        description: 'Test barbershop',
        contactNumber: '09123456789',
        approvalStatus: 'approved',
        createdAt: serverTimestamp(),
      });

      await setDoc(
        doc(db, `${shopPath}/services/${serviceId}`),
        {
          name: 'Haircut',
          description: 'Test haircut',
          price: 150,
          durationMinutes: 30,
          createdAt: serverTimestamp(),
        }
      );

      await setDoc(
        doc(db, `${shopPath}/barbers/${barberId}`),
        {
          name: 'Test Barber',
          specialization: 'Haircut',
          isActive: true,
          createdAt: serverTimestamp(),
          schedule: {
            workingDays: [1, 2, 3, 4, 5, 6, 7],
            startMinute: 480,
            endMinute: 1080,
            hasBreak: true,
            breakStartMinute: 720,
            breakEndMinute: 780,
          },
        }
      );
    }
  );
});

after(async () => {
  if (env) {
    await env.cleanup();
  }
});

// Create appointment and reservation atomically.

async function book(
  db,
  id,
  customerId,
  hour = 10,
  minute = 0,
  duration = 30
) {
  const data = appointmentData(
    customerId,
    hour,
    minute,
    duration
  );

  const dayRef = doc(db, dayPath);
  const snapshot = await getDoc(dayRef);

  const slots = snapshot.exists()
    ? { ...snapshot.data().slots }
    : {};

  for (const slot of data.reservedSlotIds) {
    slots[slot] = id;
  }

  const batch = writeBatch(db);

  batch.set(dayRef, {
    ready: true,
    slots,
    lastAppointmentId: id,
    updatedAt: serverTimestamp(),
  });

  batch.set(
    doc(db, 'appointments', id),
    data
  );

  return batch.commit();
}

// Cancel or reject and release slots atomically.

async function release(db, id, status) {
  const appointmentRef =
    doc(db, 'appointments', id);

  const appointmentSnapshot =
    await getDoc(appointmentRef);

  const appointment = appointmentSnapshot.data();

  const dayRef = doc(db, dayPath);
  const daySnapshot = await getDoc(dayRef);

  const slots = {
    ...daySnapshot.data().slots,
  };

  for (const slot of appointment.reservedSlotIds) {
    delete slots[slot];
  }

  const batch = writeBatch(db);

  batch.update(dayRef, {
    slots,
    lastAppointmentId: id,
    updatedAt: serverTimestamp(),
  });

  batch.update(appointmentRef, {
    status,
  });

  return batch.commit();
}

// TEST 1: Valid booking.

test('Valid appointment is accepted', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  const snapshot = await getDoc(
    doc(customer, dayPath)
  );

  assert.equal(snapshot.data().slots['1000'], 'a1');
  assert.equal(snapshot.data().slots['1015'], 'a1');
});

// TEST 2: Duplicate booking.

test('Duplicate appointment is denied', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertFails(
    book(customer2, 'a2', 'customer2')
  );
});

// TEST 3: Overlapping booking.

test('Overlapping appointment is denied', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1', 10, 0)
  );

  await assertFails(
    book(customer2, 'a2', 'customer2', 10, 15)
  );
});

// TEST 4: Non-overlapping booking.

test('Non-overlapping appointment is accepted', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1', 10, 0)
  );

  await assertSucceeds(
    book(customer2, 'a2', 'customer2', 10, 30)
  );
});

// TEST 5: Customer cancellation.

test('Cancellation releases reserved slots', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertSucceeds(
    release(customer, 'a1', 'cancelled')
  );

  await assertSucceeds(
    book(customer2, 'a2', 'customer2')
  );
});

// TEST 6: Owner rejection.

test('Rejection releases reserved slots', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertSucceeds(
    release(owner, 'a1', 'rejected')
  );

  await assertSucceeds(
    book(customer2, 'a2', 'customer2')
  );
});

// TEST 7: Owner approval.

test('Approval retains reserved slots', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertSucceeds(
    updateDoc(
      doc(owner, 'appointments', 'a1'),
      { status: 'approved' }
    )
  );

  await assertFails(
    book(customer2, 'a2', 'customer2')
  );
});

// TEST 8: Booking during barber break.

test('Booking during break is denied', async () => {
  await assertFails(
    book(customer, 'a1', 'customer1', 12, 0)
  );
});

// TEST 9: Booking without reservation.

test('Appointment without reservation is denied', async () => {
  await assertFails(
    setDoc(
      doc(customer, 'appointments', 'a1'),
      appointmentData('customer1')
    )
  );
});

// TEST 10: Unauthorized cancellation.

test('Another customer cannot cancel appointment', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertFails(
    updateDoc(
      doc(customer2, 'appointments', 'a1'),
      { status: 'cancelled' }
    )
  );
});

// TEST 11: Cancellation without releasing slots.

test('Cancellation without slot release is denied', async () => {
  await assertSucceeds(
    book(customer, 'a1', 'customer1')
  );

  await assertFails(
    updateDoc(
      doc(customer, 'appointments', 'a1'),
      { status: 'cancelled' }
    )
  );
});

// TEST 12: Maximum supported service duration.

test('480-minute appointment is accepted', async () => {
  await env.withSecurityRulesDisabled(
    async (context) => {
      const db = context.firestore();

      await updateDoc(
        doc(db, `${shopPath}/services/${serviceId}`),
        { durationMinutes: 480 }
      );

      await updateDoc(
        doc(db, `${shopPath}/barbers/${barberId}`),
        {
          schedule: {
            workingDays: [1, 2, 3, 4, 5, 6, 7],
            startMinute: 480,
            endMinute: 1080,
            hasBreak: false,
            breakStartMinute: 0,
            breakEndMinute: 0,
          },
        }
      );
    }
  );

  await assertSucceeds(
    book(customer, 'a1', 'customer1', 8, 0, 480)
  );
});