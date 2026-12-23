import { describe, it, expect } from '@ohos/hypium';
import { decodeWorkspace, encodeWorkspace } from '../main/ets/repository/WorkspaceCodec';
import { createDemoWorkspace } from '../main/ets/repository/DemoSeed';
import { InMemoryWorkspaceRepository } from '../main/ets/repository/InMemoryWorkspaceRepository';
import { BaseMapKind } from '../main/ets/model/Types';

export default function persistenceTest() {
  describe('WorkspacePersistence', () => {
    it('round_trip_keeps_schemes_and_coordinates', 0, () => {
      const workspace = createDemoWorkspace();
      const raw = encodeWorkspace(workspace);
      const decoded = decodeWorkspace(raw);
      expect(decoded.schemes.length).assertEqual(3);
      expect(decoded.activeSchemeId).assertEqual(workspace.activeSchemeId);
      const originalBed = workspace.schemes[0].findObject('d1_bed_a')!;
      const decodedBed = decoded.schemes[0].findObject('d1_bed_a')!;
      expect(decodedBed.x).assertEqual(originalBed.x);
      expect(decodedBed.rotation).assertEqual(originalBed.rotation);
    });

    it('broken_json_falls_back_to_demo_without_throwing', 0, () => {
      const decoded = decodeWorkspace('{this is not json');
      expect(decoded.schemes.length).assertEqual(3);
      expect(decoded.activeScheme() !== null).assertTrue();
    });

    it('missing_required_field_falls_back_to_demo', 0, () => {
      const decoded = decodeWorkspace('{"version":1,"schemes":"oops","activeSchemeId":"x"}');
      expect(decoded.schemes.length).assertEqual(3);
      expect(decoded.settings.defaultBaseMap).assertEqual(BaseMapKind.DORM_4);
    });

    it('in_memory_repository_saves_and_loads', 0, async () => {
      const repository = new InMemoryWorkspaceRepository();
      const empty = await repository.load();
      expect(empty === null).assertTrue();
      const workspace = createDemoWorkspace();
      await repository.save(workspace);
      const loaded = await repository.load();
      expect(loaded !== null).assertTrue();
      expect(loaded!.schemes.length).assertEqual(3);
      await repository.clear();
      expect(await repository.load() === null).assertTrue();
    });
  });
}
