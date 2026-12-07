const [name, email] = process.argv.slice(2);
const config = require('./config.js');
const password = config.admin.password;

if (!name || !email || !password) {
  console.error('Usage: ADMIN_PASSWORD=<password> node init.js <name> <email>');
  process.exit(1);
}

const { Role, DB } = require('./database/database.js');
const user = { name, email, password, roles: [{ role: Role.Admin }] };
DB.addUser(user)
  .then((r) => console.log('created user: ', r))
  .catch((err) => {
    console.error('Failed to create administrator:', err.message);
    process.exitCode = 1;
  });
