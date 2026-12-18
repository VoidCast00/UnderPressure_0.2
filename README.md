# Under Pressure

Play it on itch.io: https://polonium-204.itch.io/under-pressure

## Releasing to itch.io

Builds go to itch.io automatically when you push a **version tag**.
Normal pushes to `main` don't release anything, so half-finished work never ends up on the page.

### Release a new version

Commit and push your work first, then:

```
git tag v1.1
git push origin v1.1
```
