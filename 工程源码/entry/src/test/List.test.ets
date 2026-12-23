import geometryTest from './Geometry.test';
import editorTest from './Editor.test';
import persistenceTest from './Persistence.test';

export default function testsuite() {
  geometryTest();
  editorTest();
  persistenceTest();
}
