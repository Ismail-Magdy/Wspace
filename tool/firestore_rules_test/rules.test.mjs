// Checks firestore.rules Against The Firestore Emulator: Double Booking,
// Seat Limits, Price Tampering, Skipped Locks, Reschedule, Cancel, Privacy,
// Favorites.
// Run From This Folder: npm install && npm test (Needs Java 21+).
import { readFileSync } from "node:fs";
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from "@firebase/rules-unit-testing";
import {
  doc, setDoc, getDoc, writeBatch, collection, query, where, orderBy, limit,
  getDocs, serverTimestamp, Timestamp, arrayUnion, deleteDoc,
} from "firebase/firestore";

const env = await initializeTestEnvironment({
  projectId: "demo-wspace",
  firestore: { rules: readFileSync(process.argv[2], "utf8"), host: "127.0.0.1", port: 8080 },
});

const HOUR = 3600000;
const base = Math.floor(Date.now() / HOUR) * HOUR + 48 * HOUR;
let failures = 0;
async function check(name, promise, expectOk) {
  try {
    await (expectOk ? assertSucceeds(promise) : assertFails(promise));
    console.log(`ok   ${name}`);
  } catch (e) {
    failures++;
    console.log(`FAIL ${name}: ${e.message}`);
  }
}

await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, "workspaces/w1"), { name: "W", isActive: true });
  await setDoc(doc(db, "workspaces/w1/rooms/private"), {
    name: "P", roomType: "private", capacity: 1, hourlyPrice: 50, isActive: true,
  });
  await setDoc(doc(db, "workspaces/w1/rooms/shared"), {
    name: "S", roomType: "shared", capacity: 2, hourlyPrice: 37.5,
    discountedHourlyPrice: 30, isActive: true,
  });
  await setDoc(doc(db, "promo_codes/p1"), { code: "SAVE10", isActive: true });
  await setDoc(doc(db, "promo_codes/p2"), { code: "SAVE20", isActive: true });
});

const alice = env.authenticatedContext("alice", { email: "a@x.com" }).firestore();
const bob = env.authenticatedContext("bob", { email: "b@x.com" }).firestore();
const carol = env.authenticatedContext("carol", { email: "c@x.com" }).firestore();

function booking(uid, email, code, room, startMs, hours, price, extra = {}) {
  const h0 = startMs / HOUR;
  const total = price * hours;
  return {
    bookingCode: code, userId: uid, userName: "N", userEmail: email, userPhone: "",
    workspaceId: "w1", workspaceName: "W", workspaceImageUrl: "", workspaceLocation: "",
    workspaceRating: 5, roomId: room, roomName: "R", roomType: room === "shared" ? "shared" : "private",
    seatLimit: room === "shared" ? 2 : 1,
    startTime: Timestamp.fromMillis(startMs), endTime: Timestamp.fromMillis(startMs + hours * HOUR),
    dateKey: "2027-01-01", startHour: 10, durationHours: hours,
    slotIds: Array.from({ length: hours }, (_, i) => `${h0 + i}`),
    hourlyPrice: price, totalPrice: total, discountAmount: 0, promoCode: "", finalPrice: total,
    status: "pending", paymentStatus: "unpaid",
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...extra,
  };
}

async function slotState(room, id) {
  let data;
  await env.withSecurityRulesDisabled(async (ctx) => {
    data = (await getDoc(doc(ctx.firestore(), `workspaces/w1/rooms/${room}/slots/${id}`))).data();
  });
  return data;
}

// Writes A Booking And Joins Its Slots, Like The App's Transaction
async function book(db, data, { skipSlots = [] } = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, `bookings/${data.bookingCode}`), data);
  for (let i = 0; i < data.slotIds.length; i++) {
    if (skipSlots.includes(i)) continue;
    const id = data.slotIds[i];
    const ref = doc(db, `workspaces/w1/rooms/${data.roomId}/slots/${id}`);
    const existing = await slotState(data.roomId, id);
    if (existing) {
      batch.update(ref, { bookingIds: [...existing.bookingIds, data.bookingCode], lastBookingId: data.bookingCode });
    } else {
      batch.set(ref, { dateKey: data.dateKey, hour: data.startHour + i, epochHour: Number(id), bookingIds: [data.bookingCode], lastBookingId: data.bookingCode });
    }
  }
  return batch.commit();
}

await check("alice books private 2h", book(alice, booking("alice", "a@x.com", "WSP-10001", "private", base, 2, 50)), true);
await check("bob overlapping private hour denied", book(bob, booking("bob", "b@x.com", "WSP-10002", "private", base + HOUR, 2, 50)), false);
await check("bob adjacent private ok", book(bob, booking("bob", "b@x.com", "WSP-10003", "private", base + 2 * HOUR, 1, 50)), true);
await check("booking without its slots denied", book(carol, booking("carol", "c@x.com", "WSP-10004", "private", base + 5 * HOUR, 2, 50), { skipSlots: [1] }), false);
await check("wrong price denied", book(carol, booking("carol", "c@x.com", "WSP-10005", "private", base + 5 * HOUR, 1, 40)), false);
await check("wrong slot ids denied", book(carol, { ...booking("carol", "c@x.com", "WSP-10006", "private", base + 5 * HOUR, 1, 50), slotIds: ["123"] }), false);
await check("other user's id denied", book(carol, booking("alice", "a@x.com", "WSP-10007", "private", base + 5 * HOUR, 1, 50)), false);
await check("8h private booking ok (lookup limit)", book(carol, booking("carol", "c@x.com", "WSP-10008", "private", base + 10 * HOUR, 8, 50)), true);
await check("9h booking denied", book(carol, booking("carol", "c@x.com", "WSP-10009", "private", base + 30 * HOUR, 9, 50)), false);
await check("shared discounted price ok", book(alice, booking("alice", "a@x.com", "WSP-20001", "shared", base, 3, 30)), true);
await check("shared second seat ok", book(bob, booking("bob", "b@x.com", "WSP-20002", "shared", base + HOUR, 1, 37.5)), true);
await check("shared third seat denied", book(carol, booking("carol", "c@x.com", "WSP-20003", "shared", base + HOUR, 1, 37.5)), false);
await check("promo discount within total ok", book(carol, booking("carol", "c@x.com", "WSP-20004", "shared", base + 5 * HOUR, 2, 37.5, { promoCode: "SAVE10", discountAmount: 7.5, finalPrice: 67.5 })), true);
await check("discount without code denied", book(carol, booking("carol", "c@x.com", "WSP-20005", "shared", base + 9 * HOUR, 1, 37.5, { discountAmount: 5, finalPrice: 32.5 })), false);

await check("alice reads own booking", getDoc(doc(alice, "bookings/WSP-10001")), true);
await check("bob cannot read alice booking", getDoc(doc(bob, "bookings/WSP-10001")), false);
await check("missing booking code readable", getDoc(doc(bob, "bookings/WSP-99999")), true);
await check("list own bookings", getDocs(query(collection(alice, "bookings"), where("userId", "==", "alice"), orderBy("startTime", "desc"), limit(50))), true);
await check("list all bookings denied", getDocs(query(collection(alice, "bookings"), limit(50))), false);
await check("slot read signed in", getDocs(query(collection(bob, "workspaces/w1/rooms/private/slots"), where("dateKey", "==", "2027-01-01"), limit(24))), true);

// Reschedule Alice's 2h Private Booking One Hour Later Would Hit Bob's Hour; Move To +20h
{
  const h0 = (base + 20 * HOUR) / HOUR;
  const batch = writeBatch(alice);
  batch.update(doc(alice, "bookings/WSP-10001"), {
    startTime: Timestamp.fromMillis(base + 20 * HOUR), endTime: Timestamp.fromMillis(base + 22 * HOUR),
    startHour: 12, dateKey: "2027-01-02", durationHours: 2, slotIds: [`${h0}`, `${h0 + 1}`],
    totalPrice: 100, discountAmount: 0, finalPrice: 100, status: "pending",
    updatedAt: serverTimestamp(), rescheduledAt: serverTimestamp(),
  });
  for (const id of [`${base / HOUR}`, `${base / HOUR + 1}`]) {
    batch.update(doc(alice, `workspaces/w1/rooms/private/slots/${id}`), { bookingIds: [], lastBookingId: "WSP-10001" });
  }
  for (const [i, id] of [`${h0}`, `${h0 + 1}`].entries()) {
    batch.set(doc(alice, `workspaces/w1/rooms/private/slots/${id}`), { dateKey: "2027-01-02", hour: 12 + i, epochHour: Number(id), bookingIds: ["WSP-10001"], lastBookingId: "WSP-10001" });
  }
  await check("reschedule with slot moves ok", batch.commit(), true);
}
await check("bob now books the freed hour", book(bob, booking("bob", "b@x.com", "WSP-10010", "private", base + HOUR, 1, 50)), true);

{
  const batch = writeBatch(bob);
  batch.update(doc(bob, "bookings/WSP-10003"), { status: "cancelled", cancelledAt: serverTimestamp(), cancelledBy: "user", updatedAt: serverTimestamp() });
  batch.update(doc(bob, `workspaces/w1/rooms/private/slots/${base / HOUR + 2}`), { bookingIds: [], lastBookingId: "WSP-10003" });
  await check("cancel and release ok", batch.commit(), true);
}
await check("cannot edit price after booking", setDoc(doc(bob, "bookings/WSP-10010"), { finalPrice: 1 }, { merge: true }), false);
await check("cannot remove someone else's hold", writeBatch(carol).update(doc(carol, `workspaces/w1/rooms/private/slots/${base / HOUR + 1}`), { bookingIds: [], lastBookingId: "WSP-10010" }).commit(), false);

await check("promo single-result query ok", getDocs(query(collection(carol, "promo_codes"), where("code", "==", "SAVE10"), limit(1))), true);
await check("promo bulk query denied", getDocs(query(collection(carol, "promo_codes"), limit(10))), false);

// Favorites
await check("alice adds a favorite", setDoc(doc(alice, "users/alice/favorites/w1"), { workspaceId: "w1", createdAt: serverTimestamp() }), true);
await check("alice lists her favorites", getDocs(query(collection(alice, "users/alice/favorites"), orderBy("createdAt", "desc"), limit(100))), true);
await check("favorite id must match its workspace", setDoc(doc(alice, "users/alice/favorites/w2"), { workspaceId: "w1", createdAt: serverTimestamp() }), false);
await check("favorite extra fields denied", setDoc(doc(alice, "users/alice/favorites/w3"), { workspaceId: "w3", createdAt: serverTimestamp(), note: "x" }), false);
await check("bob cannot read alice favorites", getDocs(query(collection(bob, "users/alice/favorites"), limit(100))), false);
await check("bob cannot add to alice favorites", setDoc(doc(bob, "users/alice/favorites/w4"), { workspaceId: "w4", createdAt: serverTimestamp() }), false);
await check("alice removes a favorite", deleteDoc(doc(alice, "users/alice/favorites/w1")), true);

await env.cleanup();
console.log(failures === 0 ? "ALL PASSED" : `${failures} FAILED`);
process.exit(failures === 0 ? 0 : 1);
