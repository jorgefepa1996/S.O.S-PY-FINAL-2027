import { upsertById } from './emergencyCollection';

describe('upsertById', () => {
  it('adds an emergency that has not been received before', () => {
    const current = [{ id: 'EMG-1', status: 'active' }];
    const result = upsertById(current, { id: 'EMG-2', status: 'active' });

    expect(result).toEqual([
      { id: 'EMG-1', status: 'active' },
      { id: 'EMG-2', status: 'active' }
    ]);
    expect(current).toHaveLength(1);
  });

  it('updates an existing emergency without creating a duplicate', () => {
    const current = [
      { id: 'EMG-1', status: 'active' },
      { id: 'EMG-2', status: 'active' }
    ];
    const result = upsertById(current, { id: 'EMG-1', status: 'attending' });

    expect(result).toEqual([
      { id: 'EMG-1', status: 'attending' },
      { id: 'EMG-2', status: 'active' }
    ]);
    expect(result).toHaveLength(2);
    expect(current[0].status).toBe('active');
  });
});
