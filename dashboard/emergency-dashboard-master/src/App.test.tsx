import React from 'react';
import { render, screen } from '@testing-library/react';
import App from './App';

test('renders the protected operator login when no session exists', () => {
  render(<App />);
  expect(screen.getByRole('heading', { name: /bienvenido, operador/i })).toBeInTheDocument();
  expect(screen.getByRole('button', { name: /acceder al comando/i })).toBeInTheDocument();
});
