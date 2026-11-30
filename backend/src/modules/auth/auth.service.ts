import prisma from '../../config/prisma';
import { comparePassword } from '../../utils/password.utils';
import { generateToken } from '../../utils/jwt.utils';

export const login = async (email: string, password: string) => {
  const user = await prisma.user.findUnique({
    where: { email },
    include: {
      employee: true,
    },
  });

  if (!user) {
    throw new Error('Invalid credentials');
  }

  if (user.isDeleted) {
    throw new Error('Invalid credentials');
  }

  const isValid = await comparePassword(
    password,
    user.password
  );

  if (!isValid) {
    throw new Error('Invalid credentials');
  }

  const token = generateToken({
    id: user.id.toString(),
    role: user.role,
    email: user.email,
    mustChangePassword: user.mustChangePassword,
  });

  const name = user.employee
    ? `${user.employee.firstName} ${user.employee.lastName}`
    : user.email;

  return {
    token,
    user: {
      uid: user.id.toString(),
      email: user.email,
      name,
      role: user.role,
      mustChangePassword: user.mustChangePassword,
    },
  };
};