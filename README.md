# macsec
A few macOS security scripts.

---

#### Create

```
new_values.sh --account foo --service bar --keys ~/qux.gpg
```

---

#### Update

```
set_value.sh --account foo --service bar --keys ~/qux.gpg --key mykey
```

---

#### Read

```
get_value.sh --account foo --service bar --keys ~/qux.gpg --key mykey
```

#### Copy

```
get_value.sh --account foo --service bar --keys ~/qux.gpg --key mykey --copy true
```

---
