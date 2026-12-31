import React from 'react';
import { render, screen } from '@testing-library/react';
import App from './App';

// The login test does not exercise the map; isolate the dashboard view so Jest
// does not load react-leaflet's browser-only ESM entry point.
jest.mock('./components/EmergencyDashboard', () => () => <div data-testid="emergency-dashboard" />);

test('renders the protected operator login when no session exists', () => {
  render(<App />);
  expect(screen.getByRole('heading', { name: /bienvenido, operador/i })).toBeInTheDocument();
  expect(screen.getByRole('button', { name: /acceder al comando/i })).toBeInTheDocument();
});
