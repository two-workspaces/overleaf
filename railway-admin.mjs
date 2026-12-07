// Creates the first administrator from OVERLEAF_ADMIN_EMAIL and OVERLEAF_ADMIN_PASSWORD,
// before Overleaf's web server starts, so nobody else can claim the instance through
// /launchpad. Does nothing once any administrator exists.
import crypto from 'node:crypto'
import { db } from '../../../app/src/infrastructure/mongodb.mjs'
import UserRegistrationHandler from '../../../app/src/Features/User/UserRegistrationHandler.mjs'

const email = (process.env.OVERLEAF_ADMIN_EMAIL || '').trim().toLowerCase()
const password = process.env.OVERLEAF_ADMIN_PASSWORD || ''

try {
  const admin = await db.users.findOne({ isAdmin: true }, { projection: { email: 1 } })
  if (admin) {
    console.log(`railway: administrator ${admin.email} already exists`)
    process.exit(0)
  }
  const user = await UserRegistrationHandler.promises.registerNewUser({
    email,
    password,
    first_name: 'Admin',
    last_name: '',
    analyticsId: crypto.randomUUID(),
  })
  await db.users.updateOne(
    { _id: user._id },
    { $set: { isAdmin: true, 'emails.0.confirmedAt': new Date(), 'emails.0.reconfirmedAt': new Date() } }
  )
  console.log(`railway: created administrator ${email}`)
  process.exit(0)
} catch (err) {
  console.error(`railway: could not create the administrator: ${err.message}`)
  process.exit(1)
}
